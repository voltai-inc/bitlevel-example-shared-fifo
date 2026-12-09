// SPDX-License-Identifier: Apache-2.0

// The macros fv_scoreboard.sv uses, from Bitlevel's VIP library.

`ifndef FV_MACROS_SVH
`define FV_MACROS_SVH

`define FV_ASSERT(__nm__, __e__, __clk__, __rst__) \
  __nm__ : assert property (@(posedge __clk__) disable iff (__rst__) (__e__));
`define FV_COVER(__nm__, __e__, __clk__, __rst__) \
  __nm__ : cover property (@(posedge __clk__) disable iff (__rst__) (__e__));

// An elaboration-time parameter guard that cannot be ignored: a front end may
// drop a bare elaboration $error, so the guard also instantiates a module that
// does not exist, named for the error, which every tool refuses. No legal
// configuration elaborates it.
`define FV_CONFIG_ERROR(__id__, __msg__) \
  $error(__msg__);                                                                       \
  fv_config_error__``__id__ u_config_error ();

`endif  // FV_MACROS_SVH
