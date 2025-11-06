############################################
## Project Make for warning promotions
############################################

SUPPRESS_REAL_WARNINGS      = N # for cleaning up errors only
# Set PROMOTE_WARNINGS to Y to enable promotions
PROMOTE_WARNINGS = Y

ifeq ($(gui),1)
# Do note promote warnings when using interactive GUI
  PROMOTE_WARNINGS =
endif

# Compile warnings that should not be promoted until fixed
COMP_FIXME_WARNINGS = POLICI CUVDSO CUVDSI COVFHT CUVMMP CUVMPW

# Sim warnings that should not be promoted until fixed
SIM_FIXME_WARNINGS = RNDXZW

# Enable warnings for invalid array indexing
ifdef ENABLE_INDEX_WARNINGS
  COMP_OPTS_ADD += -ii_warn -ii_val
endif

# Demote non-dynamic array warnings
SIM_FIXME_WARNINGS += IIFAOB IIWOOB
# Suppress dynamic/associative/queue array warnings
SIM_FIXME_WARNINGS += RTSDAD IIRAOB RTSVAN RTSQNE
ifndef ENABLE_ALL_INDEX_WARNINGS
  SIM_OPTS_ADD += -nowarn RTSDAD -nowarn IIRAOB -nowarn RTSVAN -nowarn RTSQNE
endif

# A literal space
space :=
space +=
# join elements by given separator
join-with = $(subst $(space),$1,$(strip $2))

ifneq ($(COMP_FIXME_WARNINGS),)
	COMP_WARNINGS_ADD = xmwarn $(call join-with,:,$(COMP_FIXME_WARNINGS))
endif
ifneq ($(SIM_FIXME_WARNINGS),)
	SIM_WARNINGS_ADD  = xmwarn $(call join-with,:,$(SIM_FIXME_WARNINGS))
endif

ifeq ($(SUPPRESS_REAL_WARNINGS),Y)
  COMP_PROMOTIONS =
  SIM_PROMOTIONS =
endif

#COMP_OPTS_ADD += -nowarn CNTSEV
#SIM_OPTS_ADD += -nowarn CNTSEV

gen_comp_warnings :
	echo  "Writing: $(RUNDIR)/comp_warnings.ctl"
ifeq ($(PROMOTE_WARNINGS),Y)
	gen_sim_warnings.py --nop4 --comp
	echo "$(COMP_WARNINGS_ADD)" >> $(RUNDIR)/comp_warnings.ctl
	$(eval COMP_OPTS += -xmfile_msgcntl $(RUNDIR)/comp_warnings.ctl)
endif

gen_sim_warnings:
ifeq ($(PROMOTE_WARNINGS),Y)
	gen_sim_warnings.py --nop4 --sim
	@echo "$(SIM_WARNINGS_ADD)" >> $(RUNDIR)/sim_warnings.ctl
	$(eval SIM_OPTS += -xmfile_msgcntl $(RUNDIR)/sim_warnings.ctl)
endif

gen_compsim_warnings:
ifeq ($(PROMOTE_WARNINGS),Y)
	gen_sim_warnings.py --nop4 --comp --sim
	@echo "$(COMP_WARNINGS_ADD)" >> $(RUNDIR)/compsim_warnings.ctl
	@echo "$(SIM_WARNINGS_ADD)" >> $(RUNDIR)/compsim_warnings.ctl
	$(eval SINGLE_RUN_OPTS += -xmfile_msgcntl $(RUNDIR)/compsim_warnings.ctl)
endif

