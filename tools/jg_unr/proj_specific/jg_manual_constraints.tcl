stopat -env {demo_instance.top_gasket.Idigtop.ready_2_ready}
assume -env -name "Idigtop.ready_2_ready" {
  demo_instance.top_gasket.Idigtop.ready_2_ready == 1'b1 |=> 
  demo_instance.top_gasket.Idigtop.ready_2_ready == 1'b1
}
