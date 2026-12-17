function timeStamp = sonoVaultTimeStamp(fileName)
% timeStamp = sonoVaultTimeStamp(fileName)
% Start time of a Sono.Vault WAV file, as written by the instrument.
%
% Sono.Vault recorders split the date between the folder and the file:
%   folder  YYMMDDHH.D24    when the folder was started (year, month, day, hour)
%   file    DDHHMMSS.WAV    when the file was started (day, hour, minute, second)
% e.g.  26082522.D24\26064304.WAV  is 2026-08-26 06:43:04
%
% The year and month come from the folder. The day and time come from the
% file. A folder can run past the end of a month, so a file dated before
% its folder's own start belongs to the following month.
%
% Assumes every file starts at or after its folder's time stamp, and that
% no folder spans more than a month.
%
% FILENAME - Path to the WAV file. It must include the parent folder.
% TIMESTAMP - MATLAB datenum.
%
% Used through the 'sonovault' format of filenameToTimeStamp, e.g.
%   sf = wavFolderInfo('W:\KOMBI004\', 'sonovault');
% This function is part of the soundFolder package.
% See also: filenameToTimeStamp, guessFileNameTimestamp, wavFolderInfo

expression = ['(\d\d)(\d\d)(\d\d)(\d\d)\.D\d\d[\\/]', ...   % folder YYMMDDHH.Dnn
              '(\d\d)(\d\d)(\d\d)(\d\d)\.wav$'];            % file   DDHHMMSS.wav
tok = regexp(fileName, expression, 'tokens', 'once', 'ignorecase');
if isempty(tok)
    error('sonoVaultTimeStamp:notSonoVault', ...
        ['Not a Sono.Vault path (expected YYMMDDHH.D24%sDDHHMMSS.WAV):\n' ...
         '  %s'], filesep, fileName);
end
v = str2double(tok);
year = 2000 + v(1);   month = v(2);
folderStart = datenum(year, month, v(3), v(4), 0, 0);

timeStamp = datenum(year, month, v(5), v(6), v(7), v(8));
if timeStamp < folderStart
    % The folder ran into the next month. datenum carries month 13 over
    % into January of the next year.
    timeStamp = datenum(year, month + 1, v(5), v(6), v(7), v(8));
end
