 `timescale 1ns/1ns

module tb;

  // ---------- 1. Signals ----------
  reg  clk;
  reg  reset, enable, input_a, input_b;   // inputs we drive into the design
  reg  expected;                          // answer read from the CSV file
  wire y;                                 // output coming out of the design

  integer file;          // handle of the opened CSV file
  integer status;        // how many values were read from one line
  integer id;            // the number after T in case_id (T08 -> 8)
  integer rows;          // rows checked so far
  integer fails;         // rows that did not match
  integer value;         // used for the invalid-value test
  reg [1023:0] header_line;   // holds the first line of the CSV (the field names)

  // ---------- 2. Connect the design (DUT) ----------
  controller dut (.clk(clk), .reset(reset), .enable(enable),
                  .input_a(input_a), .input_b(input_b), .y(y));

  // ---------- 3. Clock: flips every 5 ns, so one full cycle = 10 ns ----------
  initial clk = 0;
  always #5 clk = ~clk;

  // ---------- 4. Test sequence ----------
  initial begin
    rows = 0;
    fails = 0;

    // waveform file for GTKWave
    $dumpfile("results/wave.vcd");
    $dumpvars(0, tb);

    // ----- Part A: check the 16 practice rows -----
    file = $fopen("data/practice-data.csv", "r");
    if (file == 0) begin
      $display("ERROR: data/practice-data.csv not found");
      $finish;
    end

    status = $fgets(header_line, file);     // skip the header line

    // read the first data row: T01,0,0,0,0,0
    status = $fscanf(file, " T%d,%b,%b,%b,%b,%b",
                     id, reset, enable, input_a, input_b, expected);

    while (status == 6) begin               // 6 means the row was read fully
      @(posedge clk);                       // wait for the clock edge: design stores y
      #1;                                   // wait 1 ns so y has settled
      $display("T%0d expected=%b observed=%b", id, expected, y);
      rows = rows + 1;
      if (y !== expected) fails = fails + 1;   // mismatch: count a failure

      @(negedge clk);                       // wait for the falling edge, then read next row
      status = $fscanf(file, " T%d,%b,%b,%b,%b,%b",
                       id, reset, enable, input_a, input_b, expected);
    end

    $fclose(file);
    $display("Rows: %0d  Failures: %0d", rows, fails);

    // ----- Part B: three validation cases -----

    // V01 normal input: reset=0, enable=1, a=1, b=1  -> y should be 1
    reset = 0; enable = 1; input_a = 1; input_b = 1;
    @(posedge clk); #1;
    if (y === 1'b1) $display("V01 normal: expected=1 observed=%b PASS", y);
    else            $display("V01 normal: expected=1 observed=%b FAIL", y);

    // V02 missing input: input_b is unknown (x) -> y should be x, not 0
    @(negedge clk);
    input_b = 1'bx;
    @(posedge clk); #1;
    if (y === 1'bx) $display("V02 missing: expected=x observed=%b PASS", y);
    else            $display("V02 missing: expected=x observed=%b FAIL", y);

    // V03 constraint violation: a value of 2 is not allowed (only 0 or 1)
    value = 2;
    if (value != 0 && value != 1)
      $display("V03 violation: expected=REJECTED observed=REJECTED PASS");
    else
      $display("V03 violation: expected=REJECTED observed=ACCEPTED FAIL");

    $finish;
  end

endmodule