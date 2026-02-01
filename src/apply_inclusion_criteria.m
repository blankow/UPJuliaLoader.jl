function include = apply_inclusion_criteria(Cells,varargin)
    
%apply_inclusion_criteria Determine which cells in a Cells file satisfy the uberphys inclusion criteria
%   INCLUDE = UBERPHYS.APPLY_INCLUSION_CRITERIA(CELLS) returns a logical array 
%   with values of 1 for units in the struct CELLS satisfying all inclusion criteria, 
%   and values of 0 otherwise.
%
%   INCLUDE = UBERPHYS.APPLY_INCLUSION_CRITERIA(CELLS,'MIN_VALUE_FIELD',MIN_VALUE_FIELD_NAME)
%   uses the column MIN_VALUE_FIELD_NAME in the
%   uberphys_unit_inclusion_critera.csv table for the mininum allowed
%   parameter values instead of the default column.
%
%   INCLUDE = UBERPHYS.APPLY_INCLUSION_CRITERIA(CELLS,'MAX_VALUE_FIELD',MAX_VALUE_FIELD_NAME)
%   uses the column MAX_VALUE_FIELD_NAME in the
%   uberphys_unit_inclusion_critera.csv table for the maxinum allowed
%   parameter values instead of the default column.
%
%   Examples:
%
%   >> filepaths = uberphys.locate_Cells_files('A324_2023_07_24')
%   >> Cells = load(filepaths{1});
%   >> uberphys.apply_inclusion_criteria(Cells)
%   ans = 
% 
%       325×1 logical array
% 
%           0
%           1
%           1
%           1
%           
%           ...

    %% function argument parsing and validation
    T = uberphys.get_inclusion_criteria();
    p=inputParser;
    p.addParameter('min_value_field','min_value',@(x)validateattributes(x,{'string','char'},{'nonempty'}));
    p.addParameter('max_value_field','max_value',@(x)validateattributes(x,{'string','char'},{'nonempty'}));  
    p.addParameter('quiet',false,@(x)validateattributes(x,{'logical'},{'scalar'}));
    p.parse(varargin{:});
    params=p.Results;
    if ~isscalar(string(params.min_value_field))
        error('parameter "min_value_field" must be a character vector or string scalar.');
    end
    if ~isscalar(string(params.max_value_field))
        error('parameter "max_value_field" must be a character vector or string scalar.');
    end    
    nparam = height(T); 
    min_value = T.(params.min_value_field);    
    max_value = T.(params.max_value_field);
    if any(min_value>max_value)
        error('Values of "min_value" must be less than or equal to corresponding elements of "max_value"');
    end
    if ~isstruct(Cells.quality_metrics) || ~isscalar(Cells.quality_metrics)
        error('quality metrics must be a scalar struct.');
    end
    ncells = unique(structfun(@numel,Cells.quality_metrics));
    if numel(ncells)>1
        error('quality metrics must be a scalar struct whose fields all the have the same number of elements.');
    end
    %% apply inclusion criteria, looping over parameters
    include = true(ncells,1);
    for i=1:nparam
        if ~isfield(Cells.quality_metrics,T.parameter(i))
            if ~params.quiet
                warning('%s is a unit inclusion parameter but is not a field of the quality_metrics struct. This criterion will be skipped.',T.parameter(i));
            end
            continue
        end
        out_of_range = Cells.quality_metrics.(T.parameter(i)) < min_value(i) | Cells.quality_metrics.(T.parameter(i)) > max_value(i);
        if any(out_of_range)
            include ( out_of_range ) = false;
            if ~params.quiet
                fprintf('%d units out of necessary range [%g,%g] for parameter %s.\n',sum(out_of_range),min_value(i),max_value(i),T.parameter(i));
            end
        end
    end
    if ~params.quiet
        fprintf('%d of %d units (%.1f%%) DO NOT satisfy inclusion criteria.\n',sum(~include),numel(include),100*sum(~include)./numel(include));
    end
end