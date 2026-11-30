// bin2dec.v: splits a number 0 to 359 into hundreds, tens and ones digits
module bin2dec (value, hundreds, tens, ones);

    input [8:0] value;
    output [3:0] hundreds, tens, ones;

    wire [8:0] under100;
    assign hundreds = value / 9'd100;
    assign under100 = value % 9'd100;
    assign tens = under100 / 9'd10;
    assign ones = under100 % 9'd10;

endmodule
