function [BestSeed, Conv_History, BestFitness] = cgo_optimize(CostFunction, Var_Number, MaxIter, Seed_Number, verbose)
%CGO_OPTIMIZE Chaos Game Optimization of filter coefficients in [-1, 1].
%   [BestSeed, Conv_History, BestFitness] = cgo_optimize(CostFunction,
%   Var_Number, MaxIter, Seed_Number) minimizes CostFunction(x) over
%   x in [-1, 1]^Var_Number.
%
%   Adapted from the CGO source code v1.0 by Siamak Talatahari and Mahdi
%   Azizi (see THIRD_PARTY_NOTICES.md): S. Talatahari, M. Azizi, "Chaos Game
%   Optimization: a novel metaheuristic algorithm", Artif. Intell. Rev. 54
%   (2021) 917-1004.
if nargin < 5, verbose = true; end
LB = -1*ones(1, Var_Number);
UB = 1*ones(1, Var_Number);

%% Initialization
Seed = zeros(Seed_Number, Var_Number);
Fun_eval = zeros(Seed_Number, 1);
for i = 1:Seed_Number
    Seed(i, :) = unifrnd(LB, UB);
    Fun_eval(i, :) = CostFunction(Seed(i, :));
end
Conv_History = zeros(MaxIter, 1);
NewSeed = zeros(4, Var_Number);
Fun_evalNew = zeros(4, 1);

%% Search process
for Iter = 1:MaxIter
    for i = 1:Seed_Number
        [~, idbest] = min(Fun_eval);
        BestSeed = Seed(idbest, :);
        % Random numbers
        I = randi([1, 2], 1, 12);          % Beta and gamma
        Ir = randi([0, 1], 1, 5);
        % Random group and its mean
        RandGroupNumber = randperm(Seed_Number, 1);
        RandGroup = randperm(Seed_Number, RandGroupNumber);
        MeanGroup = mean(Seed(RandGroup, :)).*(length(RandGroup) ~= 1) ...
            + Seed(RandGroup(1, 1), :)*(length(RandGroup) == 1);
        % New seeds
        Alfa(1, :) = rand(1, Var_Number);
        Alfa(2, :) = 2*rand(1, Var_Number) - 1;
        Alfa(3, :) = (Ir(1)*rand(1, Var_Number) + 1);
        Alfa(4, :) = (Ir(2)*rand(1, Var_Number) + (~Ir(2)));
        ii = randi([1, 4], 1, 3);
        SelectedAlfa = Alfa(ii, :);

        NewSeed(1, :) = Seed(i, :) + SelectedAlfa(1, :).*(I(1)*BestSeed - I(2)*MeanGroup);
        NewSeed(2, :) = BestSeed + SelectedAlfa(2, :).*(I(3)*MeanGroup - I(4)*Seed(i, :));
        NewSeed(3, :) = MeanGroup + SelectedAlfa(3, :).*(I(5)*BestSeed - I(6)*Seed(i, :));
        NewSeed(4, :) = unifrnd(LB, UB);
        for j = 1:4
            NewSeed(j, :) = bound(NewSeed(j, :), UB, LB);
            Fun_evalNew(j, :) = CostFunction(NewSeed(j, :));
        end
        Seed = [Seed; NewSeed]; %#ok<AGROW>
        Fun_eval = [Fun_eval; Fun_evalNew]; %#ok<AGROW>
    end
    [Fun_eval, SortOrder] = sort(Fun_eval);
    Seed = Seed(SortOrder, :);
    BestFitness = Fun_eval(1);
    BestSeed = Seed(1, :);
    Seed = Seed(1:Seed_Number, :);
    Fun_eval = Fun_eval(1:Seed_Number, :);

    Conv_History(Iter) = BestFitness;
    if verbose
        disp(['Iteration ' num2str(Iter) ': Best Cost = ' num2str(BestFitness)]);
    end
end
end

function x = bound(x, UB, LB)
x(x > UB) = UB(x > UB);
x(x < LB) = LB(x < LB);
end
