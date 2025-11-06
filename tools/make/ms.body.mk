
netlist: rundir_setup
ifeq ($(ms),1)
ifeq ($(netlist),1)
	$(info ################)
	$(info Building netlist)
	$(info ################)
	rm -rf $(SIM_NET_DIR)/
	unl_netlist -l $(LIB) -c $(CELL) -v $(config) -d $(NETLIST_DIR) $(UNL_FILE_OPTS) $(UNL_REBIND_OPTS) --modelfile $(SPECTRE_DIR)/$(mdl).scs
	cp -f $(SIM_NET_DIR)/.amsbind.scs $(RUNDIR)
else
	$(info ###################)
	$(info Referencing netlist)
	$(info ###################)
	cp -f $(SIM_NET_DIR)/.amsbind.scs $(RUNDIR)
endif
endif

rundir_setup:
ifeq ($(ms),1)
	echo //Auto-generated transient setup > $(RUNDIR)/tran.scs
	echo simulator lang=spectre >> $(RUNDIR)/tran.scs
	echo $(SPECTRE_TRANS) >> $(RUNDIR)/tran.scs
endif

# separate out the copying of amsbind out so it can be
# used for sim part of the regression
cp_amsbind:
ifeq ($(ms),1)
ifeq ($(netlist),1)
	cp -f $(DYN_NETLIST_DIR)/$(CELL)/$(config)/.amsbind.scs $(RUNDIR)
else
	cp -f $(SIM_NET_DIR)/.amsbind.scs $(RUNDIR)
endif
endif

