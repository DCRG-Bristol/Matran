classdef CardTest < matlab.unittest.TestCase
    % Known-answer tests for the Nastran cards written by mni.printing.cards.
    % Short format cards use 8 character fields, long format cards 16 character fields.

    methods(Test)
        function gridTest(testCase)
            testCase.verifyCard(mni.printing.cards.GRID(1001,[1;2.5;-3]), ...
                "GRID    1001            1.      2.5     -3.");
            testCase.verifyCard(mni.printing.cards.GRID(1001,[1;2.5;-3],"CP",5,"CD",6), ...
                "GRID    1001    5       1.      2.5     -3.     6");
        end
        function gridLongFormatTest(testCase)
            card = mni.printing.cards.GRID(1001,[1;2.5;-3]);
            card.LongFormat = true;
            testCase.verifyCard(card, ...
                ["GRID*   1001                            1.              2.5             *", ...
                 "*       -3."]);
        end
        function mat1Test(testCase)
            % fields: MID, E, G, NU, RHO
            testCase.verifyCard(mni.printing.cards.MAT1(1,"E",71.7e9,"NU",0.33,"RHO",2810), ...
                "MAT1    1       7.17+10         .33     2810.");
        end
        function spc1Test(testCase)
            testCase.verifyCard(mni.printing.cards.SPC1(3,123456,[10 11]), ...
                "SPC1    3       123456  10      11");
        end
        function cbeamTest(testCase)
            offsets = "                        0.      0.      0.      0.      0.      0.";
            testCase.verifyCard(mni.printing.cards.CBEAM(1,2,3,4,"x",[0;1;0]), ...
                ["CBEAM   1       2       3       4       0.      1.      0.", offsets]);
            testCase.verifyCard(mni.printing.cards.CBEAM(1,2,3,4,"G0",7), ...
                ["CBEAM   1       2       3       4       7", offsets]);
        end
        function cbarWithG0Test(testCase)
            testCase.verifyCard(mni.printing.cards.CBAR(1,2,3,4,"G0",7), ...
                "CBAR    1       2       3       4       7");
        end
        function cbarWithOrientationVectorTest(testCase)
            % the offsets are optional: leaving them out used to fail with 'Index exceeds array bounds'
            testCase.verifyCard(mni.printing.cards.CBAR(1,2,3,4,"X",[0;1;0]), ...
                "CBAR    1       2       3       4       0.      1.      0.");
        end
        function cbarWithOffsetsTest(testCase)
            card = mni.printing.cards.CBAR(1,2,3,4,"X",[0;1;0],"Wa",[1;2;3],"Wb",[4;5;6]);
            testCase.verifyCard(card, ...
                ["CBAR    1       2       3       4       0.      1.      0.", ...
                 "                        1.      2.      3.      4.      5.      6."]);
        end
        function cbarNeedsOrientationTest(testCase)
            testCase.verifyError(@() testCase.cardText(mni.printing.cards.CBAR(1,2,3,4)),'mni:CBAR:NoOrientation');
        end
    end

    methods(Access=private)
        function txt = cardText(testCase,card)
            file = [tempname,'.bdf'];
            testCase.addTeardown(@() delete(file));
            fid = fopen(file,'w');
            closeFile = onCleanup(@() fclose(fid));
            card.writeToFile(fid);
            clear closeFile
            txt = string(fileread(file));
        end
        function verifyCard(testCase,card,expectedLines)
            % compares line by line, ignoring the blank padding at the end of each line
            lines = regexprep(splitlines(strip(testCase.cardText(card),'right')),'\s+$','');
            testCase.verifyEqual(lines(:)',expectedLines(:)');
        end
    end
end
