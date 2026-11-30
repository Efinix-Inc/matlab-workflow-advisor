function [regexpStr, outKey] = regexpLibrary(num)
%
% Examples:
%
% 1: regexp( '| Tool Version : Vivado v.2023.1 (win64) Build 3865809 Sun May  7 15:05:29 MDT 2023', 'v\.(\d{4}\.\d+)', 'tokens', 'once' );
%    ans = {'2023.1'}
% 2: regexp( '| Tool Version : Vivado v.2023.1(win64) Build 3865809 Sun May  7 15:05:29 MDT 2023', '\d{4}\.\d+', 'match', 'once' );
%    ans = '2023.1'
% 3: regexp( '| Tool Version : Vivado v.2023.1.1 (win64) Build 3865809 Sun May  7 15:05:29 MDT 2023', '\b\d{4}\.\d+', 'match', 'once' );
%    ans = {'2023.1.1'}
% 4: regexp( '| Block RAM Tile    |   64.5 |     0 |          0 |       312 | 20.51 |', '\d+\.\d+|\d+', 'match' );
%    ans = {'64.5'}    {'0'}    {'0'}    {'312'}    {'20.51'}
% 5: regexp('; Total block memory bits         ; 17,314 / 2,764,800 ( < 1 % )                    ;', '(?<=;[^;]*;[^;]*?)([0-9,]+)(?=[^;]*;)', 'match');
%    ans = {'17,314'}    {'2,764,800'}    {'1'}
% 6: regexp('; Total block memory bits         ; 17,314 / 2,764,800 ( < 1.7 % )                    ;', '(?<=;[^;]*;[^;]*?)([0-9,.]+)(?=[^;]*;)', 'match');
%    ans = {'17,314'}    {'2,764,800'}    {'1.7'}
% 7: regexp( '; Quartus Prime Version           ; 21.1.1 Build 850 06/23/2022 SJ Standard Edition ;', '\d{2}\.\d+', 'match', 'once' );
%    ans = '21.1'
% 8: regexp( '; Clock Skew                ; -0.094 ;       ;             ;            ;       ;       ;', '(?<=;[^;]*;[^;]*?)([0-9-.]+)(?=[^;]*;)', 'match', 'once' );
%    ans = '-0.094'
% 9: regexp( 'Slack (VIOLATED) :        -2.448ns  (required time - arrival time)', '[0-9-.]+', 'match', 'once' );
%    ans = '-2.448'

C = {...
    1  , 'v\.(\d{4}\.\d+)', 'tokens',                       'Extract release year (4-digits) followed by .mainReleaseNumber. Word must start with v.';...
    2  , '\d{4}\.\d+', 'match',                             'Extract release year (4-digits) followed by .mainReleaseNumber.';...
    3  , 'v\.(\d{4}(?:\.\d+)+)', 'tokens',                  'Extract release year (4-digits) followed by .mainReleaseNumber and optionally .updateNumber.  Word must start with v.';...
    4  , '\d+\.\d+|\d+', 'match',                           'Extract all decimal or integer numbers.';...
    5  , '(?<=;[^;]*;[^;]*?)([0-9,]+)(?=[^;]*;)', 'match',  'Extract all integer numbers between the second and third semicolon. The comma as thousand separator is allowed.';...
    6  , '(?<=;[^;]*;[^;]*?)([0-9,.]+)(?=[^;]*;)', 'match', 'Extract all decimal or integer numbers between the second and third semicolon.';...
    7  , '\d{2}\.\d+', 'match',                             'Extract release year (2-digits) followed by .mainReleaseNumber.';...
    8  , '(?<=;[^;]*;[^;]*?)([0-9-.]+)(?=[^;]*;)', 'match', 'Extract decimal numbers (also negative) between the second and third semicolon.';...
    9  , '[0-9-.]+', 'match',                               'Extract decimal numbers (also negative).';...
    };
T = cell2table(C,'VariableNames',{'Index','RegexpStr','OutKey','Usage'});

if nargin < 1
    regexpStr = T;
    outKey = '';
else
    regexpStr = T.RegexpStr{num};
    outKey = T.OutKey{num};
end