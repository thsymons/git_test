sim_uvm_error = self.createCriterion(
    name="sim_uvm_error",
    signature="UVM_ERROR",
    waivers=[
        "^UVM_ERROR\s*:\s*\d+\s*$",
        "^Number\s+of\s+caught\s+",
        "^Number\s+of\s+demoted\s+"
    ],
    bin_item="\d+\.\d+us.+?\[(\S+?)\]",
    all_clear="^UVM_ERROR\s+:\s+0",
    help="Ability to handle uvm errors"
)

sim_uvm_warning = self.createCriterion(
    name="sim_uvm_warning",
    signature="UVM_WARNING",
    waivers=[
        "^UVM_WARNING\s*:\s*\d+\s*$",
        "^Number\s+of\s+caught\s+",
        "^Number\s+of\s+demoted\s+"
    ],
    all_clear="^UVM_WARNING\s+:\s+0",
    help="Ability to handle uvm warnings"
)

sim_uvm_fatal = self.createCriterion(
    name="sim_uvm_fatal",
    signature="UVM_FATAL",
    waivers=[
        "^UVM_FATAL\s*:\s*\d+\s*$",
        "^Number\s+of\s+caught\s+",
        "^Number\s+of\s+demoted\s+"
    ],
    all_clear="^UVM_FATAL\s+:\s+0",
    bin_item="\d+\.\d+us.+?\[(\S+?)\]",
    help="Ability to handle uvm fatal errors"
)

sim_error_non_assertion = self.createCriterion(
    name="sim_error_non_assertion",
    signature=["(\bError\b|^\bFatal\b|^\bFail\b|^\s*error\b|^\s*fatal\b|^\s*fail\b|Timing violation|\*E|\*F|\*SE|SIGTERM)"],
    waivers=["MIKEYBUS_MONITOR","UVM_", "\*E,ASRTST\s+"]
)

sim_error_assertion = self.createCriterion(
    name="sim_error_assertion",
    signature="(?:\*E,ASRTST)\s*\((.+?)\): \((time .+?)\) Assertion (.+?) has failed",
    bin_item="Assertion (.+?) has failed"
)

sim_complete = self.createCriterion(
    name="sim_complete",
    all_clear="^Simulation\s+complete"
)

build_error = self.createCriterion(
    name="build_error",
    signature=["\*E,","\*F,", "\*SE"]
)

formal_error = self.createCriterion(
    name="formal_error",
    signature=["-\s+cex\s+:\s+0\s+","-\s+ar_cex\s+:\s+0\s+","-\s+undetermined\s+:\s+0\s+","-\s+unprocessed\s+:\s+0\s+","-\s+error\s+:\s+0\s+"]
)

assertion_states = self.createCriterion(
    name="assertion_states",
    start_signature="^\s*Disabled\s+Finish\s+Failed\s+Vacuous\s+Attempt\s+Assertion Name\s*$",
    end_signature="^\s*Total Assertions.+?Failing Assertions.+?Unchecked Assertions.+?$",
    bin_item="^\s*([^\s]+)\s+([^\s]+)\s+([^\s]+)\s+([^\s]+)\s+([^\s]+)\s+(.+?)\s*$"
)

cov_merge_error = self.createCriterion(
    name="cov_merge_error",
    signature=["\*E", "\*SE"]
)

cov_report_error = self.createCriterion(
    name="cov_report_error",
    signature=["\*E", "\*SE"]
)
###
