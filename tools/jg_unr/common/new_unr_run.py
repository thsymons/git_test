#!/tools/common/linux/python/3.5.0/bin/python3

import os, sys, csv, argparse, shutil, re
from os import urandom
from struct import unpack
from openpyxl import load_workbook

# parse the command line to get the constraints list file: $WORK/chip/$PROJ/unr_constraints/unr_constraints.lst
parser = argparse.ArgumentParser()
parser.add_argument('-list', action='store', dest='constraints_list', default='UNDEF', type=str)
parser.add_argument('-out', action='store', dest='outfile', default='UNDEF', type=str)
args = parser.parse_args()

constraints_list_file = None
if(args.constraints_list is None):
    print("WARNING: -list argument not supplied to script - will attempt to get list from default workspace location...\n",flush=True)
    if((os.environ.get('WORK') is not None) and (os.environ.get('PROJ') is not None)):
        default_loc = os.path.abspath(os.path.join(os.environ.get('WORK'), 'chip', os.environ.get('PROJ'), 'unr_constraints', 'unr_constraints.lst'))
        if os.path.isfile(default_loc):
            constraints_list_file = default_loc
        else:
            print("ERROR: Could not find constraints file from default location " + default_loc + " - exiting...\n",flush=True)
            sys.exit(1)
    else:
        print("ERROR: make sure you are inside an ace environment - since WORK and PROJ environment variables are needed to evaluation default constraints file location.\n",flush=True)
        sys.exit(1)
else:
    constraints_list_file = args.constraints_list
    if not os.path.isfile(os.path.abspath(constraints_list_file)):
        print("ERROR: the -list file passed on the command line " + constraints_list_file + " does not exist. Exiting...\n",flush=True)
        sys.exit(1)

constraints_outfile = None
if(args.outfile is None):
    print("ERROR: -o <outfile> argument not supplied to script - exiting...\n",flush=True)
    sys.exit(1)
else:
    constraints_outfile = args.outfile
if os.path.isfile(os.path.abspath(constraints_outfile)):
    bkup_outfile = constraints_outfile + str(unpack("<L", urandom(4))[0])
    shutil.move(constraints_outfile, bkup_outfile)
    print("WARNING: Moving pre-existing output file " + constraints_outfile + " to " + bkup_outfile + "\n",flush=True)
outfile_handle = open(constraints_outfile, 'w') 

# parse the constraints list file for the csv / xlsx file inputs and their respective hierarchies
# the format (per line) should be: <file location> <hierarchy> 
constraints_dict = {}
constraints_list_filehandle = open(constraints_list_file, 'r')
error_in_parse = False
for line in constraints_list_filehandle.readlines():
    line = line.rstrip('\n')
    # split the line and update the constraints_dict
    line_pieces = line.split()
    if(len(line_pieces) == 2):
        constraints_file_path = line_pieces[0]
        constraints_hier      = line_pieces[1]
        constraints_file_path = constraints_file_path.replace("$WORK", os.environ.get('WORK'))
        if not os.path.isfile(os.path.abspath(constraints_file_path)):
            print("ERROR: this line points to a non-existent constraints file location.",flush=True)
            print(line + "\n")
            error_in_parse = True
        else:
            constraints_dict[constraints_hier] = constraints_file_path
if error_in_parse:
    print("ERROR: one or more errors encountered in parsing the constraints list file - exiting...\n",flush=True)
    sys.exit(1)

# now read each constraints file
for design_hier in constraints_dict.keys():
    if constraints_dict[design_hier].endswith('.csv'):
        print("INFO: Parsing csv file " + constraints_dict[design_hier],flush=True)
        with open(constraints_dict[design_hier], newline='') as csvfile_handle:
            outfile_handle.write("# " + constraints_dict[design_hier] + "\n")
            csv_reader = csv.reader(csvfile_handle, delimiter=',', quotechar='|')
            line_num = 1
            for row in csv_reader:
                if((len(row)==5) or (len(row)==4)):
                    sig_name = row[1]
                    sig_val  = row[2]
                    if((sig_val is None) or not(re.search(r'^(\d+)', sig_val))):
                        continue
                    # if it is not in bus notation, assume single bit / wire assignment
                    if re.search(r'^(\d+)\'', sig_val):
                        # get the width of the bus
                        bus_width = (re.search(r'^(\d+)\'', sig_val)).group(1)
                        # check if the signal has already been defined as a bus
                        if((not re.search(r'\]\s*?$', sig_name)) and (not(int(bus_width) == 1))):
                            sig_name = sig_name + '[' + str(int(bus_width) - 1) + ':0]'
                    sig_name = design_hier + '.' + sig_name.strip()
                    outfile_handle.write("if { [catch {stopat {" + sig_name + "} } msg] } {\n")
                    outfile_handle.write("  puts \"WARNING (" + constraints_dict[design_hier] + ") $msg\"\n")
                    outfile_handle.write("}\n")
                    outfile_handle.write("if { [catch { assume -name {" + sig_name + "} {" + sig_name + " == " + sig_val + "} } msg] } {\n")
                    outfile_handle.write("  puts \"WARNING (" + constraints_dict[design_hier] + ") $msg\"\n")
                    outfile_handle.write("}\n")
            outfile_handle.write("\n\n")            
    elif constraints_dict[design_hier].endswith('.xlsx'):
        print("INFO: Parsing xlsx file " + constraints_dict[design_hier] + "\n",flush=True)
        wb = load_workbook(filename=constraints_dict[design_hier], read_only=True)
        sheets = wb.get_sheet_names()
        if(not('Constraints' in sheets)):
            print("ERROR: Could not find sheet named Constraints in " + constraints_dict[design_hier] + " - skipping the file ...\n",flush=True)
            continue
        ws = wb['Constraints']
        inside_definitions = False
        for row in ws.rows:
            if(row[1].value == 'Net/Register'):
                inside_definitions = True
                continue
            if(not inside_definitions):
                continue
            if((row[1].value is None) or (row[2].value is None)):
                continue
            sig_name = row[1].value
            sig_val  = row[2].value
            if not(re.search(r'^(\d+)', sig_val)):
                continue
            # if it is not in bus notation, assume single bit / wire assignment
            if re.search(r'^(\d+)\'', sig_val):
                # get the width of the bus
                bus_width = (re.search(r'^(\d+)\'', sig_val)).group(1)
                # check if the signal has already been defined as a bus
                if((not re.search(r'\]\s*?$', sig_name)) and (not(int(bus_width) == 1))):
                    sig_name = sig_name + '[' + str(int(bus_width) - 1) + ':0]'
            sig_name = design_hier + '.' + sig_name        
            outfile_handle.write("cutpoint -add " + sig_name + "\n")
            outfile_handle.write("constraint -add -pin " + sig_name + " " + sig_val + "\n")
        outfile_handle.write("\n\n")            
    else:
        print("ERROR: The file " + constraints_dict[design_hier] + " is not in csv or xslx format - skipping the file...\n",flush=True)
        continue

outfile_handle.close()

