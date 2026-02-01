function log = get_brain_regions()
% RETURN a table indicating the brain region of each electrode on each implanted probe
    path=which('uberphys_brain_regions.csv');
    if ~isfile(path)
        uberphysfolder = fileparts(fileparts(fileparts(mfilename('fullpath'))));
        path= fullfile(uberphysfolder, 'anatomy', 'uberphys_brain_regions.csv');
    end
    if ~isfile(path)
        error('cannot find the table of brain regions')
    end
    opts = detectImportOptions(path,'TextType','string');
    opts = opts.setvartype('serial','string');    
    warning('off','MATLAB:table:ModifiedAndSavedVarnames');
    log=readtable(path,opts);
    log.serial = str2double(log.serial);
    warning('on','MATLAB:table:ModifiedAndSavedVarnames');
end