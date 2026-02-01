function T = get_inclusion_criteria()
% RETURN a table containing the UberPhys unit inclusion criteria table
    path=which('uberphys_unit_inclusion_criteria.csv');
    if ~isfile(path)
        uberphysfolder = fileparts(fileparts(fileparts(mfilename('fullpath'))));
        path= fullfile(uberphysfolder, 'logs', 'uberphys_unit_inclusion_criteria.csv');
    end
    if ~isfile(path)
        error('cannot find the inclusion criteria table')
    end
    opts = detectImportOptions(path,'TextType','string');
    warning('off','MATLAB:table:ModifiedAndSavedVarnames');
    T=readtable(path,opts);
    warning('on','MATLAB:table:ModifiedAndSavedVarnames');
end