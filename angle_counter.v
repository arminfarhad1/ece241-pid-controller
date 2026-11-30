module angle_counter (clock, resetn, step, angle, ones, tens, hundreds);

    input clock, resetn, step;
    output reg [8:0] angle;                
    output reg [3:0] ones, tens, hundreds; 

    always @(posedge clock)
    begin
        if (!resetn)
        begin
            angle <= 9'd0;
            ones <= 4'd0;
            tens <= 4'd0;
            hundreds <= 4'd0;
        end
        else if (step)
        begin
            if (angle == 9'd359)
            begin
                angle <= 9'd0;
                ones <= 4'd0;
                tens <= 4'd0;
                hundreds <= 4'd0;
            end
            else
            begin
                angle <= angle + 1'b1;
                if (ones == 4'd9)
                begin
                    ones <= 4'd0;
                    if (tens == 4'd9)
                    begin
                        tens <= 4'd0;
                        hundreds <= hundreds + 1'b1;
                    end
                    else
                        tens <= tens + 1'b1;
                end
                else
                    ones <= ones + 1'b1;
            end
        end
    end

endmodule



module sin_rom (a, s);

    input [8:0] a;
    output reg signed [7:0] s;

    always @(*)
    begin
        case (a)
            9'd0: s = 8'sd0;
            9'd1: s = 8'sd1;
            9'd2: s = 8'sd2;
            9'd3: s = 8'sd3;
            9'd4: s = 8'sd3;
            9'd5: s = 8'sd4;
            9'd6: s = 8'sd5;
            9'd7: s = 8'sd6;
            9'd8: s = 8'sd7;
            9'd9: s = 8'sd8;
            9'd10: s = 8'sd9;
            9'd11: s = 8'sd10;
            9'd12: s = 8'sd10;
            9'd13: s = 8'sd11;
            9'd14: s = 8'sd12;
            9'd15: s = 8'sd13;
            9'd16: s = 8'sd14;
            9'd17: s = 8'sd15;
            9'd18: s = 8'sd15;
            9'd19: s = 8'sd16;
            9'd20: s = 8'sd17;
            9'd21: s = 8'sd18;
            9'd22: s = 8'sd19;
            9'd23: s = 8'sd20;
            9'd24: s = 8'sd20;
            9'd25: s = 8'sd21;
            9'd26: s = 8'sd22;
            9'd27: s = 8'sd23;
            9'd28: s = 8'sd23;
            9'd29: s = 8'sd24;
            9'd30: s = 8'sd25;
            9'd31: s = 8'sd26;
            9'd32: s = 8'sd26;
            9'd33: s = 8'sd27;
            9'd34: s = 8'sd28;
            9'd35: s = 8'sd29;
            9'd36: s = 8'sd29;
            9'd37: s = 8'sd30;
            9'd38: s = 8'sd31;
            9'd39: s = 8'sd31;
            9'd40: s = 8'sd32;
            9'd41: s = 8'sd33;
            9'd42: s = 8'sd33;
            9'd43: s = 8'sd34;
            9'd44: s = 8'sd35;
            9'd45: s = 8'sd35;
            9'd46: s = 8'sd36;
            9'd47: s = 8'sd37;
            9'd48: s = 8'sd37;
            9'd49: s = 8'sd38;
            9'd50: s = 8'sd38;
            9'd51: s = 8'sd39;
            9'd52: s = 8'sd39;
            9'd53: s = 8'sd40;
            9'd54: s = 8'sd40;
            9'd55: s = 8'sd41;
            9'd56: s = 8'sd41;
            9'd57: s = 8'sd42;
            9'd58: s = 8'sd42;
            9'd59: s = 8'sd43;
            9'd60: s = 8'sd43;
            9'd61: s = 8'sd44;
            9'd62: s = 8'sd44;
            9'd63: s = 8'sd45;
            9'd64: s = 8'sd45;
            9'd65: s = 8'sd45;
            9'd66: s = 8'sd46;
            9'd67: s = 8'sd46;
            9'd68: s = 8'sd46;
            9'd69: s = 8'sd47;
            9'd70: s = 8'sd47;
            9'd71: s = 8'sd47;
            9'd72: s = 8'sd48;
            9'd73: s = 8'sd48;
            9'd74: s = 8'sd48;
            9'd75: s = 8'sd48;
            9'd76: s = 8'sd49;
            9'd77: s = 8'sd49;
            9'd78: s = 8'sd49;
            9'd79: s = 8'sd49;
            9'd80: s = 8'sd49;
            9'd81: s = 8'sd49;
            9'd82: s = 8'sd50;
            9'd83: s = 8'sd50;
            9'd84: s = 8'sd50;
            9'd85: s = 8'sd50;
            9'd86: s = 8'sd50;
            9'd87: s = 8'sd50;
            9'd88: s = 8'sd50;
            9'd89: s = 8'sd50;
            9'd90: s = 8'sd50;
            9'd91: s = 8'sd50;
            9'd92: s = 8'sd50;
            9'd93: s = 8'sd50;
            9'd94: s = 8'sd50;
            9'd95: s = 8'sd50;
            9'd96: s = 8'sd50;
            9'd97: s = 8'sd50;
            9'd98: s = 8'sd50;
            9'd99: s = 8'sd49;
            9'd100: s = 8'sd49;
            9'd101: s = 8'sd49;
            9'd102: s = 8'sd49;
            9'd103: s = 8'sd49;
            9'd104: s = 8'sd49;
            9'd105: s = 8'sd48;
            9'd106: s = 8'sd48;
            9'd107: s = 8'sd48;
            9'd108: s = 8'sd48;
            9'd109: s = 8'sd47;
            9'd110: s = 8'sd47;
            9'd111: s = 8'sd47;
            9'd112: s = 8'sd46;
            9'd113: s = 8'sd46;
            9'd114: s = 8'sd46;
            9'd115: s = 8'sd45;
            9'd116: s = 8'sd45;
            9'd117: s = 8'sd45;
            9'd118: s = 8'sd44;
            9'd119: s = 8'sd44;
            9'd120: s = 8'sd43;
            9'd121: s = 8'sd43;
            9'd122: s = 8'sd42;
            9'd123: s = 8'sd42;
            9'd124: s = 8'sd41;
            9'd125: s = 8'sd41;
            9'd126: s = 8'sd40;
            9'd127: s = 8'sd40;
            9'd128: s = 8'sd39;
            9'd129: s = 8'sd39;
            9'd130: s = 8'sd38;
            9'd131: s = 8'sd38;
            9'd132: s = 8'sd37;
            9'd133: s = 8'sd37;
            9'd134: s = 8'sd36;
            9'd135: s = 8'sd35;
            9'd136: s = 8'sd35;
            9'd137: s = 8'sd34;
            9'd138: s = 8'sd33;
            9'd139: s = 8'sd33;
            9'd140: s = 8'sd32;
            9'd141: s = 8'sd31;
            9'd142: s = 8'sd31;
            9'd143: s = 8'sd30;
            9'd144: s = 8'sd29;
            9'd145: s = 8'sd29;
            9'd146: s = 8'sd28;
            9'd147: s = 8'sd27;
            9'd148: s = 8'sd26;
            9'd149: s = 8'sd26;
            9'd150: s = 8'sd25;
            9'd151: s = 8'sd24;
            9'd152: s = 8'sd23;
            9'd153: s = 8'sd23;
            9'd154: s = 8'sd22;
            9'd155: s = 8'sd21;
            9'd156: s = 8'sd20;
            9'd157: s = 8'sd20;
            9'd158: s = 8'sd19;
            9'd159: s = 8'sd18;
            9'd160: s = 8'sd17;
            9'd161: s = 8'sd16;
            9'd162: s = 8'sd15;
            9'd163: s = 8'sd15;
            9'd164: s = 8'sd14;
            9'd165: s = 8'sd13;
            9'd166: s = 8'sd12;
            9'd167: s = 8'sd11;
            9'd168: s = 8'sd10;
            9'd169: s = 8'sd10;
            9'd170: s = 8'sd9;
            9'd171: s = 8'sd8;
            9'd172: s = 8'sd7;
            9'd173: s = 8'sd6;
            9'd174: s = 8'sd5;
            9'd175: s = 8'sd4;
            9'd176: s = 8'sd3;
            9'd177: s = 8'sd3;
            9'd178: s = 8'sd2;
            9'd179: s = 8'sd1;
            9'd180: s = 8'sd0;
            9'd181: s = -8'sd1;
            9'd182: s = -8'sd2;
            9'd183: s = -8'sd3;
            9'd184: s = -8'sd3;
            9'd185: s = -8'sd4;
            9'd186: s = -8'sd5;
            9'd187: s = -8'sd6;
            9'd188: s = -8'sd7;
            9'd189: s = -8'sd8;
            9'd190: s = -8'sd9;
            9'd191: s = -8'sd10;
            9'd192: s = -8'sd10;
            9'd193: s = -8'sd11;
            9'd194: s = -8'sd12;
            9'd195: s = -8'sd13;
            9'd196: s = -8'sd14;
            9'd197: s = -8'sd15;
            9'd198: s = -8'sd15;
            9'd199: s = -8'sd16;
            9'd200: s = -8'sd17;
            9'd201: s = -8'sd18;
            9'd202: s = -8'sd19;
            9'd203: s = -8'sd20;
            9'd204: s = -8'sd20;
            9'd205: s = -8'sd21;
            9'd206: s = -8'sd22;
            9'd207: s = -8'sd23;
            9'd208: s = -8'sd23;
            9'd209: s = -8'sd24;
            9'd210: s = -8'sd25;
            9'd211: s = -8'sd26;
            9'd212: s = -8'sd26;
            9'd213: s = -8'sd27;
            9'd214: s = -8'sd28;
            9'd215: s = -8'sd29;
            9'd216: s = -8'sd29;
            9'd217: s = -8'sd30;
            9'd218: s = -8'sd31;
            9'd219: s = -8'sd31;
            9'd220: s = -8'sd32;
            9'd221: s = -8'sd33;
            9'd222: s = -8'sd33;
            9'd223: s = -8'sd34;
            9'd224: s = -8'sd35;
            9'd225: s = -8'sd35;
            9'd226: s = -8'sd36;
            9'd227: s = -8'sd37;
            9'd228: s = -8'sd37;
            9'd229: s = -8'sd38;
            9'd230: s = -8'sd38;
            9'd231: s = -8'sd39;
            9'd232: s = -8'sd39;
            9'd233: s = -8'sd40;
            9'd234: s = -8'sd40;
            9'd235: s = -8'sd41;
            9'd236: s = -8'sd41;
            9'd237: s = -8'sd42;
            9'd238: s = -8'sd42;
            9'd239: s = -8'sd43;
            9'd240: s = -8'sd43;
            9'd241: s = -8'sd44;
            9'd242: s = -8'sd44;
            9'd243: s = -8'sd45;
            9'd244: s = -8'sd45;
            9'd245: s = -8'sd45;
            9'd246: s = -8'sd46;
            9'd247: s = -8'sd46;
            9'd248: s = -8'sd46;
            9'd249: s = -8'sd47;
            9'd250: s = -8'sd47;
            9'd251: s = -8'sd47;
            9'd252: s = -8'sd48;
            9'd253: s = -8'sd48;
            9'd254: s = -8'sd48;
            9'd255: s = -8'sd48;
            9'd256: s = -8'sd49;
            9'd257: s = -8'sd49;
            9'd258: s = -8'sd49;
            9'd259: s = -8'sd49;
            9'd260: s = -8'sd49;
            9'd261: s = -8'sd49;
            9'd262: s = -8'sd50;
            9'd263: s = -8'sd50;
            9'd264: s = -8'sd50;
            9'd265: s = -8'sd50;
            9'd266: s = -8'sd50;
            9'd267: s = -8'sd50;
            9'd268: s = -8'sd50;
            9'd269: s = -8'sd50;
            9'd270: s = -8'sd50;
            9'd271: s = -8'sd50;
            9'd272: s = -8'sd50;
            9'd273: s = -8'sd50;
            9'd274: s = -8'sd50;
            9'd275: s = -8'sd50;
            9'd276: s = -8'sd50;
            9'd277: s = -8'sd50;
            9'd278: s = -8'sd50;
            9'd279: s = -8'sd49;
            9'd280: s = -8'sd49;
            9'd281: s = -8'sd49;
            9'd282: s = -8'sd49;
            9'd283: s = -8'sd49;
            9'd284: s = -8'sd49;
            9'd285: s = -8'sd48;
            9'd286: s = -8'sd48;
            9'd287: s = -8'sd48;
            9'd288: s = -8'sd48;
            9'd289: s = -8'sd47;
            9'd290: s = -8'sd47;
            9'd291: s = -8'sd47;
            9'd292: s = -8'sd46;
            9'd293: s = -8'sd46;
            9'd294: s = -8'sd46;
            9'd295: s = -8'sd45;
            9'd296: s = -8'sd45;
            9'd297: s = -8'sd45;
            9'd298: s = -8'sd44;
            9'd299: s = -8'sd44;
            9'd300: s = -8'sd43;
            9'd301: s = -8'sd43;
            9'd302: s = -8'sd42;
            9'd303: s = -8'sd42;
            9'd304: s = -8'sd41;
            9'd305: s = -8'sd41;
            9'd306: s = -8'sd40;
            9'd307: s = -8'sd40;
            9'd308: s = -8'sd39;
            9'd309: s = -8'sd39;
            9'd310: s = -8'sd38;
            9'd311: s = -8'sd38;
            9'd312: s = -8'sd37;
            9'd313: s = -8'sd37;
            9'd314: s = -8'sd36;
            9'd315: s = -8'sd35;
            9'd316: s = -8'sd35;
            9'd317: s = -8'sd34;
            9'd318: s = -8'sd33;
            9'd319: s = -8'sd33;
            9'd320: s = -8'sd32;
            9'd321: s = -8'sd31;
            9'd322: s = -8'sd31;
            9'd323: s = -8'sd30;
            9'd324: s = -8'sd29;
            9'd325: s = -8'sd29;
            9'd326: s = -8'sd28;
            9'd327: s = -8'sd27;
            9'd328: s = -8'sd26;
            9'd329: s = -8'sd26;
            9'd330: s = -8'sd25;
            9'd331: s = -8'sd24;
            9'd332: s = -8'sd23;
            9'd333: s = -8'sd23;
            9'd334: s = -8'sd22;
            9'd335: s = -8'sd21;
            9'd336: s = -8'sd20;
            9'd337: s = -8'sd20;
            9'd338: s = -8'sd19;
            9'd339: s = -8'sd18;
            9'd340: s = -8'sd17;
            9'd341: s = -8'sd16;
            9'd342: s = -8'sd15;
            9'd343: s = -8'sd15;
            9'd344: s = -8'sd14;
            9'd345: s = -8'sd13;
            9'd346: s = -8'sd12;
            9'd347: s = -8'sd11;
            9'd348: s = -8'sd10;
            9'd349: s = -8'sd10;
            9'd350: s = -8'sd9;
            9'd351: s = -8'sd8;
            9'd352: s = -8'sd7;
            9'd353: s = -8'sd6;
            9'd354: s = -8'sd5;
            9'd355: s = -8'sd4;
            9'd356: s = -8'sd3;
            9'd357: s = -8'sd3;
            9'd358: s = -8'sd2;
            9'd359: s = -8'sd1;

            default: s = 8'sd0;
        endcase
    end

endmodule





module hex7seg (digit, seg);

    input [3:0] digit;              // a digit, 0 to 9
    output reg [6:0] seg;           // the 7 segments (0 = segment on)

    always @(*)
    begin
        case (digit)
            4'd0: seg = 7'b1000000;
            4'd1: seg = 7'b1111001;
            4'd2: seg = 7'b0100100;
            4'd3: seg = 7'b0110000;
            4'd4: seg = 7'b0011001;
            4'd5: seg = 7'b0010010;
            4'd6: seg = 7'b0000010;
            4'd7: seg = 7'b1111000;
            4'd8: seg = 7'b0000000;
            4'd9: seg = 7'b0010000;
            default: seg = 7'b1111111;
        endcase
    end

endmodule
