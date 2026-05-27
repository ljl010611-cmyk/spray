function stl_ga_optimizer_layered()
clc;clear   
%% 创建参数设置界面
    % 创建参数配置界面
    param_fig = figure('Name', 'STL模型喷涂优化参数设置', 'Position', [200 200 650 980], ...
                      'NumberTitle', 'off', 'MenuBar', 'none', 'Resize', 'on');
    
    % 面板1：遗传算法参数
    uipanel('Title', '遗传算法参数', 'Position', [0.05 0.78 0.9 0.21], 'Parent', param_fig);
    uicontrol('Style', 'text', 'Position', [30 880 150 20], 'String', '种群大小:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    pop_size_edit = uicontrol('Style', 'edit', 'Position', [190 880 100 20], 'String', '200', 'Parent', param_fig);
    
    uicontrol('Style', 'text', 'Position', [30 850 150 20], 'String', '最大迭代次数:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    max_generations_edit = uicontrol('Style', 'edit', 'Position', [190 850 100 20], 'String', '3000', 'Parent', param_fig);
    
    uicontrol('Style', 'text', 'Position', [30 820 150 20], 'String', '交叉概率:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    crossover_rate_edit = uicontrol('Style', 'edit', 'Position', [190 820 100 20], 'String', '0.8', 'Parent', param_fig);
    
    uicontrol('Style', 'text', 'Position', [300 880 150 20], 'String', '变异概率:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    mutation_rate_edit = uicontrol('Style', 'edit', 'Position', [460 880 100 20], 'String', '0.02', 'Parent', param_fig);
    
    % 添加自动计算选项
    uicontrol('Style', 'checkbox', 'Position', [300 850 150 20], 'String', '自动计算沉积模型数量', ...
              'Value', 1, 'Callback', @toggle_auto_models, 'Tag', 'auto_models_checkbox', 'Parent', param_fig);
    
    % 沉积模型数量输入框（初始禁用，因为默认自动计算）
    numModels_edit = uicontrol('Style', 'edit', 'Position', [460 850 100 20], 'String', '自动', ...
                             'Enable', 'off', 'Tag', 'numModels_edit', 'Parent', param_fig);
    
    uicontrol('Style', 'text', 'Position', [300 820 150 20], 'String', '精英个体数量:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    elite_count_edit = uicontrol('Style', 'edit', 'Position', [460 820 100 20], 'String', '5', 'Parent', param_fig);
    
    % 添加模型复杂度估计滑块
    uicontrol('Style', 'text', 'Position', [30 798 150 20], 'String', '模型复杂度估计:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    complexity_slider = uicontrol('Style', 'slider', 'Position', [190 795 200 20], 'Min', 1, 'Max', 5, 'Value', 3, ...
                                 'SliderStep', [0.1 0.25], 'Callback', @update_complexity_estimate, 'Tag', 'complexity_slider', 'Parent', param_fig);
    complexity_text = uicontrol('Style', 'text', 'Position', [400 795 150 20], 'String', '中等(1.0)', 'HorizontalAlignment', 'left', 'Tag', 'complexity_text', 'Parent', param_fig);
    
    % 面板2：模型参数（增加自动选项控制）
    uipanel('Title', '模型参数', 'Position', [0.05 0.70 0.9 0.18], 'Parent', param_fig);
    uicontrol('Style', 'text', 'Position', [30 770 150 20], 'String', '最大厚度(μm):', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    alpha_edit = uicontrol('Style', 'edit', 'Position', [190 770 100 20], 'String', '100', 'Parent', param_fig);
    
    uicontrol('Style', 'text', 'Position', [30 740 150 20], 'String', '衰减系数:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    beta_edit = uicontrol('Style', 'edit', 'Position', [190 740 100 20], 'String', '1.5', 'Parent', param_fig);
    
    % 自动计算喷涂半径选项
    uicontrol('Style', 'checkbox', 'Position', [300 770 150 20], 'String', '自动计算喷涂半径', ...
              'Value', 1, 'Callback', @toggle_auto_radius, 'Tag', 'auto_radius_checkbox', 'Parent', param_fig);
    
    uicontrol('Style', 'text', 'Position', [30 710 150 20], 'String', '有效作用半径(cm):', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    R_edit = uicontrol('Style', 'edit', 'Position', [190 710 100 20], 'String', '自动', ...
                      'Enable', 'off', 'Tag', 'R_edit', 'Parent', param_fig);
    
    uicontrol('Style', 'text', 'Position', [300 740 150 20], 'String', '最小有效厚度:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    min_thickness_edit = uicontrol('Style', 'edit', 'Position', [460 740 100 20], 'String', '0.001', 'Parent', param_fig);
    
    uicontrol('Style', 'text', 'Position', [300 710 150 20], 'String', '最大有效厚度:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    max_thickness_edit = uicontrol('Style', 'edit', 'Position', [460 710 100 20], 'String', '2000', 'Parent', param_fig);
    
    % 自动计算边界距离选项
    uicontrol('Style', 'checkbox', 'Position', [30 680 150 20], 'String', '自动计算边界距离', ...
              'Value', 1, 'Callback', @toggle_auto_boundary, 'Tag', 'auto_boundary_checkbox', 'Parent', param_fig);
    
    uicontrol('Style', 'text', 'Position', [190 680 150 20], 'String', '与边界最小距离(cm):', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    min_boundary_distance_edit = uicontrol('Style', 'edit', 'Position', [350 680 100 20], 'String', '自动', ...
                                          'Enable', 'off', 'Tag', 'min_boundary_distance_edit', 'Parent', param_fig);
    
    % 自动计算底面偏移选项
    uicontrol('Style', 'checkbox', 'Position', [30 650 150 20], 'String', '自动计算底面偏移', ...
              'Value', 1, 'Callback', @toggle_auto_offset, 'Tag', 'auto_offset_checkbox', 'Parent', param_fig);
    
    % 新增：底面偏移参数
    uicontrol('Style', 'text', 'Position', [190 650 150 20], 'String', '底面偏移高度(cm):', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    base_offset_edit = uicontrol('Style', 'edit', 'Position', [350 650 100 20], 'String', '自动', ...
                                'Enable', 'off', 'Tag', 'base_offset_edit', 'Parent', param_fig);
    
    uicontrol('Style', 'text', 'Position', [460 650 180 20], 'String', '(模型底面向上偏移距离)', 'HorizontalAlignment', 'left', 'Parent', param_fig, 'FontSize', 9);
    
    % 面板3：适应度函数参数（固定权重）
    uipanel('Title', '适应度函数参数', 'Position', [0.05 0.59 0.9 0.11], 'Parent', param_fig);
    uicontrol('Style', 'text', 'Position', [30 650 150 20], 'String', '覆盖率权重:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    coverage_weight_edit = uicontrol('Style', 'edit', 'Position', [190 650 100 20], 'String', '0.7', 'Parent', param_fig);
    
    uicontrol('Style', 'text', 'Position', [30 620 150 20], 'String', '均匀性权重:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    uniformity_weight_edit = uicontrol('Style', 'edit', 'Position', [190 620 100 20], 'String', '0.3', 'Parent', param_fig);
    
    uicontrol('Style', 'text', 'Position', [300 650 150 20], 'String', '边界点惩罚因子:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    boundary_penalty_factor_edit = uicontrol('Style', 'edit', 'Position', [460 650 100 20], 'String', '0.02', 'Parent', param_fig);
    
    uicontrol('Style', 'text', 'Position', [300 620 150 20], 'String', '厚度均匀性误差(%):', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    thickness_uniformity_error_edit = uicontrol('Style', 'edit', 'Position', [460 620 100 20], 'String', '20', 'Parent', param_fig);
    
    % 面板4：改进的自适应覆盖率参数
    uipanel('Title', '改进的自适应覆盖率参数', 'Position', [0.05 0.48 0.9 0.11], 'Parent', param_fig);
    
    % 添加目标覆盖率控件
    uicontrol('Style', 'text', 'Position', [30 560 150 20], 'String', '目标覆盖率(%):', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    target_coverage_edit = uicontrol('Style', 'edit', 'Position', [190 560 100 20], 'String', '99.0', 'Parent', param_fig);
    
    % 添加每次增加的沉积模型数量控件（改为更小的增量）
    uicontrol('Style', 'text', 'Position', [30 530 150 20], 'String', '每次增加模型数:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    models_increment_edit = uicontrol('Style', 'edit', 'Position', [190 530 100 20], 'String', '1', 'Parent', param_fig);
    
    % 改进的触发增加模型的无改进代数（增加到200代）
    uicontrol('Style', 'text', 'Position', [300 560 150 20], 'String', '触发增加的无改进代数:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    trigger_generations_edit = uicontrol('Style', 'edit', 'Position', [460 560 100 20], 'String', '200', 'Parent', param_fig);

    % 添加最小覆盖率增长率要求（提高稳定性）
    uicontrol('Style', 'text', 'Position', [300 530 150 20], 'String', '最小覆盖率增长率(%):', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    min_coverage_improvement_edit = uicontrol('Style', 'edit', 'Position', [460 530 100 20], 'String', '0.05', 'Parent', param_fig);
    
    % 面板5：自适应分层参数
    uipanel('Title', '自适应分层参数', 'Position', [0.05 0.32 0.9 0.16], 'Parent', param_fig);
    
    % 是否启用自适应分层
    enable_adaptive_layering = uicontrol('Style', 'checkbox', 'Position', [30 470 200 20], ...
                                        'String', '启用自适应分层计算', 'Value', 1, ...
                                        'Callback', @toggle_adaptive_layering, 'Parent', param_fig);
    
    % 手动设置层数（当不启用自适应时）
    uicontrol('Style', 'text', 'Position', [30 440 150 20], 'String', '手动设置层数:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    manual_num_layers_edit = uicontrol('Style', 'edit', 'Position', [190 440 100 20], 'String', '3', 'Enable', 'off', 'Tag', 'manual_layers', 'Parent', param_fig);
    
    % 手动重叠比例
    uicontrol('Style', 'text', 'Position', [30 410 150 20], 'String', '手动层重叠比例:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    manual_overlap_ratio_edit = uicontrol('Style', 'edit', 'Position', [190 410 100 20], 'String', '0.2', 'Enable', 'off', 'Tag', 'manual_overlap', 'Parent', param_fig);
    
    % 自适应分层复杂度因子
    uicontrol('Style', 'text', 'Position', [300 470 180 20], 'String', '自适应分层复杂度因子:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    adaptive_complexity_factor_edit = uicontrol('Style', 'edit', 'Position', [480 470 80 20], 'String', '1.2', 'Parent', param_fig);
    
    % 重叠区域厚度比例系数
    uicontrol('Style', 'text', 'Position', [300 440 180 20], 'String', '重叠区域厚度比例系数:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    overlap_thickness_ratio_edit = uicontrol('Style', 'edit', 'Position', [480 440 80 20], 'String', '0.6', 'Parent', param_fig);
    
    % 自动计算层高度选项
    uicontrol('Style', 'checkbox', 'Position', [300 410 180 20], 'String', '自动计算层高度范围', ...
              'Value', 1, 'Callback', @toggle_auto_layer_heights, 'Tag', 'auto_layer_heights_checkbox', 'Parent', param_fig);
    
    % 最小层高度
    uicontrol('Style', 'text', 'Position', [30 380 150 20], 'String', '最小层高度(cm):', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    min_layer_height_edit = uicontrol('Style', 'edit', 'Position', [190 380 100 20], 'String', '自动', ...
                                     'Enable', 'off', 'Tag', 'min_layer_height_edit', 'Parent', param_fig);
    
    % 最大层高度
    uicontrol('Style', 'text', 'Position', [300 380 150 20], 'String', '最大层高度(cm):', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    max_layer_height_edit = uicontrol('Style', 'edit', 'Position', [480 380 80 20], 'String', '自动', ...
                                     'Enable', 'off', 'Tag', 'max_layer_height_edit', 'Parent', param_fig);
    
    % 厚度平滑过渡权重
    uicontrol('Style', 'text', 'Position', [300 380 150 20], 'String', '厚度平滑过渡权重:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    thickness_smooth_weight_edit = uicontrol('Style', 'edit', 'Position', [480 380 80 20], 'String', '50', 'Parent', param_fig);
    
    % 面板6：传统分层优化参数
    uipanel('Title', '传统分层优化参数', 'Position', [0.05 0.19 0.9 0.13], 'Parent', param_fig);
    
    % 是否启用分层优化选项
    enable_layered_opt = uicontrol('Style', 'checkbox', 'Position', [30 330 200 20], ...
                                  'String', '启用传统分层优化', 'Value', 0, ...
                                  'Parent', param_fig);
    
    uicontrol('Style', 'text', 'Position', [30 300 150 20], 'String', '层子迭代次数:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    layer_generations_edit = uicontrol('Style', 'edit', 'Position', [190 300 100 20], 'String', '2000', 'Parent', param_fig);
    
    uicontrol('Style', 'text', 'Position', [300 330 150 20], 'String', '最终整体迭代次数:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    final_generations_edit = uicontrol('Style', 'edit', 'Position', [460 330 100 20], 'String', '2000', 'Parent', param_fig);
    
    % 添加是否启用聚类选项
    enable_clustering = uicontrol('Style', 'checkbox', 'Position', [300 300 200 20], ...
                                 'String', '启用点合并阶段聚类', 'Value', 0, ...
                                 'Tag', 'enable_clustering', ...
                                 'Parent', param_fig);
    
    % 面板7：并行计算设置
    uipanel('Title', '并行计算设置', 'Position', [0.05 0.14 0.9 0.05], 'Parent', param_fig);
    
    enable_parallel = uicontrol('Style', 'checkbox', 'Position', [30 150 200 20], ...
                              'String', '启用并行计算', 'Value', 1, ...
                              'Parent', param_fig);
    
    uicontrol('Style', 'text', 'Position', [300 150 150 20], 'String', '并行工作池大小:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    parallel_pool_size_edit = uicontrol('Style', 'edit', 'Position', [460 150 100 20], 'String', '8', 'Parent', param_fig);
    
    % 面板8：高级参数设置（增加自动选项控制）
    uipanel('Title', '高级参数设置', 'Position', [0.05 0.05 0.9 0.09], 'Parent', param_fig);
    
    % 锦标赛选择大小
    uicontrol('Style', 'text', 'Position', [30 110 150 20], 'String', '锦标赛选择大小:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    tournament_size_edit = uicontrol('Style', 'edit', 'Position', [190 110 100 20], 'String', '5', 'Parent', param_fig);
    
    % 收敛阈值
    uicontrol('Style', 'text', 'Position', [30 80 150 20], 'String', '收敛阈值:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    convergence_threshold_edit = uicontrol('Style', 'edit', 'Position', [190 80 100 20], 'String', '1e-5', 'Parent', param_fig);
    
    % 自动计算变异参数选项
    uicontrol('Style', 'checkbox', 'Position', [300 110 150 20], 'String', '自动计算变异参数', ...
              'Value', 1, 'Callback', @toggle_auto_mutation, 'Tag', 'auto_mutation_checkbox', 'Parent', param_fig);
    
    % X坐标变异标准差
    uicontrol('Style', 'text', 'Position', [460 110 100 20], 'String', 'X变异标准差:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    sigma_x_edit = uicontrol('Style', 'edit', 'Position', [560 110 60 20], 'String', '自动', ...
                            'Enable', 'off', 'Tag', 'sigma_x_edit', 'Parent', param_fig);
    
    % Y坐标变异标准差
    uicontrol('Style', 'text', 'Position', [460 80 100 20], 'String', 'Y变异标准差:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    sigma_y_edit = uicontrol('Style', 'edit', 'Position', [560 80 60 20], 'String', '自动', ...
                            'Enable', 'off', 'Tag', 'sigma_y_edit', 'Parent', param_fig);
    
    % 自动计算多样性参数选项
    uicontrol('Style', 'checkbox', 'Position', [300 50 150 20], 'String', '自动计算多样性阈值', ...
              'Value', 1, 'Callback', @toggle_auto_diversity, 'Tag', 'auto_diversity_checkbox', 'Parent', param_fig);
    
    % 多样性距离阈值
    uicontrol('Style', 'text', 'Position', [30 50 150 20], 'String', '多样性距离阈值:', 'HorizontalAlignment', 'left', 'Parent', param_fig);
    distance_threshold_edit = uicontrol('Style', 'edit', 'Position', [190 50 100 20], 'String', '自动', ...
                                       'Enable', 'off', 'Tag', 'distance_threshold_edit', 'Parent', param_fig);
    
    % 开始按钮
    uicontrol('Style', 'pushbutton', 'Position', [250, 20, 100, 30], ...
             'String', '开始优化', 'Callback', @start_optimization, ...
             'Parent', param_fig);
    
    % 回调函数：切换自动/手动设置沉积模型数量
    function toggle_auto_models(src, ~)
        auto_models = get(src, 'Value');
        numModels_edit_handle = findobj(param_fig, 'Tag', 'numModels_edit');
        
        if auto_models
            set(numModels_edit_handle, 'Enable', 'off');
            set(numModels_edit_handle, 'String', '自动');
        else
            set(numModels_edit_handle, 'Enable', 'on');
            set(numModels_edit_handle, 'String', '300');
        end
    end
    
    % 回调函数：切换自动/手动设置喷涂半径
    function toggle_auto_radius(src, ~)
        auto_radius = get(src, 'Value');
        R_edit_handle = findobj(param_fig, 'Tag', 'R_edit');
        
        if auto_radius
            set(R_edit_handle, 'Enable', 'off');
            set(R_edit_handle, 'String', '自动');
        else
            set(R_edit_handle, 'Enable', 'on');
            set(R_edit_handle, 'String', '5');
        end
    end
    
    % 回调函数：切换自动/手动设置边界距离
    function toggle_auto_boundary(src, ~)
        auto_boundary = get(src, 'Value');
        boundary_edit_handle = findobj(param_fig, 'Tag', 'min_boundary_distance_edit');
        
        if auto_boundary
            set(boundary_edit_handle, 'Enable', 'off');
            set(boundary_edit_handle, 'String', '自动');
        else
            set(boundary_edit_handle, 'Enable', 'on');
            set(boundary_edit_handle, 'String', '2');
        end
    end
    
    % 回调函数：切换自动/手动设置底面偏移
    function toggle_auto_offset(src, ~)
        auto_offset = get(src, 'Value');
        offset_edit_handle = findobj(param_fig, 'Tag', 'base_offset_edit');
        
        if auto_offset
            set(offset_edit_handle, 'Enable', 'off');
            set(offset_edit_handle, 'String', '自动');
        else
            set(offset_edit_handle, 'Enable', 'on');
            set(offset_edit_handle, 'String', '0.01');
        end
    end
    
    % 回调函数：切换自动/手动设置层高度
    function toggle_auto_layer_heights(src, ~)
        auto_heights = get(src, 'Value');
        min_height_handle = findobj(param_fig, 'Tag', 'min_layer_height_edit');
        max_height_handle = findobj(param_fig, 'Tag', 'max_layer_height_edit');
        
        if auto_heights
            set(min_height_handle, 'Enable', 'off');
            set(min_height_handle, 'String', '自动');
            set(max_height_handle, 'Enable', 'off');
            set(max_height_handle, 'String', '自动');
        else
            set(min_height_handle, 'Enable', 'on');
            set(min_height_handle, 'String', '4.5');
            set(max_height_handle, 'Enable', 'on');
            set(max_height_handle, 'String', '7.5');
        end
    end
    
    % 回调函数：切换自动/手动设置变异参数
    function toggle_auto_mutation(src, ~)
        auto_mutation = get(src, 'Value');
        sigma_x_handle = findobj(param_fig, 'Tag', 'sigma_x_edit');
        sigma_y_handle = findobj(param_fig, 'Tag', 'sigma_y_edit');
        
        if auto_mutation
            set(sigma_x_handle, 'Enable', 'off');
            set(sigma_x_handle, 'String', '自动');
            set(sigma_y_handle, 'Enable', 'off');
            set(sigma_y_handle, 'String', '自动');
        else
            set(sigma_x_handle, 'Enable', 'on');
            set(sigma_x_handle, 'String', '2');
            set(sigma_y_handle, 'Enable', 'on');
            set(sigma_y_handle, 'String', '2');
        end
    end
    
    % 回调函数：切换自动/手动设置多样性阈值
    function toggle_auto_diversity(src, ~)
        auto_diversity = get(src, 'Value');
        diversity_handle = findobj(param_fig, 'Tag', 'distance_threshold_edit');
        
        if auto_diversity
            set(diversity_handle, 'Enable', 'off');
            set(diversity_handle, 'String', '自动');
        else
            set(diversity_handle, 'Enable', 'on');
            set(diversity_handle, 'String', '5');
        end
    end
    
    % 回调函数：切换自适应分层
    function toggle_adaptive_layering(src, ~)
        adaptive_enabled = get(src, 'Value');
        manual_layers_handle = findobj(param_fig, 'Tag', 'manual_layers');
        manual_overlap_handle = findobj(param_fig, 'Tag', 'manual_overlap');
        
        if adaptive_enabled
            set(manual_layers_handle, 'Enable', 'off');
            set(manual_overlap_handle, 'Enable', 'off');
        else
            set(manual_layers_handle, 'Enable', 'on');
            set(manual_overlap_handle, 'Enable', 'on');
        end
    end
    
    % 回调函数：更新复杂度估计
    function update_complexity_estimate(src, ~)
        value = get(src, 'Value');
        labels = {'非常简单', '简单', '中等', '复杂', '非常复杂'};
        factors = {'0.8', '0.9', '1.0', '1.1', '1.2'};
        idx = max(1, min(5, round(value)));
        set(findobj(param_fig, 'Tag', 'complexity_text'), 'String', [labels{idx}, '(', factors{idx}, ')']);
    end
    
    % 开始优化的回调函数
    function start_optimization(~, ~)
        % 读取遗传算法参数
        pop_size = str2double(get(pop_size_edit, 'String'));
        max_generations = str2double(get(max_generations_edit, 'String'));
        crossover_rate = str2double(get(crossover_rate_edit, 'String'));
        mutation_rate = str2double(get(mutation_rate_edit, 'String'));
        
        % 读取沉积模型数量设置
        auto_models = get(findobj(param_fig, 'Tag', 'auto_models_checkbox'), 'Value');
        if auto_models
            numModels = -1; % 使用特殊值表示自动计算
        else
            numModels = str2double(get(numModels_edit, 'String'));
        end
        
        % 读取用户设置的复杂度因子
        complexity_value = get(findobj(param_fig, 'Tag', 'complexity_slider'), 'Value');
        user_complexity_factor = 0.8 + (complexity_value - 1) * 0.1; % 将1-5映射到0.8-1.2
        
        elite_count = str2double(get(elite_count_edit, 'String'));
        
        % 读取模型参数
        alpha = str2double(get(alpha_edit, 'String'));
        beta = str2double(get(beta_edit, 'String'));
        
        % R参数处理
        auto_radius = get(findobj(param_fig, 'Tag', 'auto_radius_checkbox'), 'Value');
        if auto_radius
            R = -1; % 标记为自动计算
        else
            R = str2double(get(R_edit, 'String'));
        end
        
        min_thickness = str2double(get(min_thickness_edit, 'String'));
        max_thickness = str2double(get(max_thickness_edit, 'String'));
        
        % 边界距离参数处理
        auto_boundary = get(findobj(param_fig, 'Tag', 'auto_boundary_checkbox'), 'Value');
        if auto_boundary
            min_boundary_distance = -1; % 标记为自动计算
        else
            min_boundary_distance = str2double(get(min_boundary_distance_edit, 'String'));
        end
        
        % 底面偏移参数处理
        auto_offset = get(findobj(param_fig, 'Tag', 'auto_offset_checkbox'), 'Value');
        if auto_offset
            base_offset = -1; % 标记为自动计算
        else
            base_offset = str2double(get(base_offset_edit, 'String'));
        end
        
        % 读取适应度函数参数（固定权重）
        coverage_weight = str2double(get(coverage_weight_edit, 'String'));
        uniformity_weight = str2double(get(uniformity_weight_edit, 'String'));
        boundary_penalty_factor = str2double(get(boundary_penalty_factor_edit, 'String'));
        thickness_uniformity_error = str2double(get(thickness_uniformity_error_edit, 'String')) / 100.0; % 转换为0-1范围
        
        % 读取改进的自适应覆盖率参数
        target_coverage = str2double(get(target_coverage_edit, 'String')) / 100.0; % 转换为0-1范围
        models_increment = str2double(get(models_increment_edit, 'String'));
        trigger_generations = str2double(get(trigger_generations_edit, 'String'));
        min_coverage_improvement = str2double(get(min_coverage_improvement_edit, 'String')) / 100.0; % 转换为0-1范围
        
        % 读取自适应分层参数
        use_adaptive_layering = get(enable_adaptive_layering, 'Value');
        adaptive_complexity_factor = str2double(get(adaptive_complexity_factor_edit, 'String'));
        overlap_thickness_ratio = str2double(get(overlap_thickness_ratio_edit, 'String'));
        
        % 层高度参数处理
        auto_layer_heights = get(findobj(param_fig, 'Tag', 'auto_layer_heights_checkbox'), 'Value');
        if auto_layer_heights
            min_layer_height = -1; % 标记为自动计算
            max_layer_height = -1; % 标记为自动计算
        else
            min_layer_height = str2double(get(min_layer_height_edit, 'String'));
            max_layer_height = str2double(get(max_layer_height_edit, 'String'));
        end
        
        thickness_smooth_weight = str2double(get(thickness_smooth_weight_edit, 'String'));
        
        % 读取传统分层优化参数
        use_layered_optimization = get(enable_layered_opt, 'Value');
        manual_num_layers = str2double(get(manual_num_layers_edit, 'String'));
        manual_overlap_ratio = str2double(get(manual_overlap_ratio_edit, 'String'));
        layer_generations = str2double(get(layer_generations_edit, 'String'));
        final_generations = str2double(get(final_generations_edit, 'String'));
        
        % 读取是否启用聚类
        use_clustering = get(findobj(param_fig, 'Tag', 'enable_clustering'), 'Value');
        
        % 读取并行计算设置
        use_parallel = get(enable_parallel, 'Value');
        parallel_pool_size = str2double(get(parallel_pool_size_edit, 'String'));
        
        % 读取高级参数
        tournament_size = str2double(get(tournament_size_edit, 'String'));
        convergence_threshold = str2double(get(convergence_threshold_edit, 'String'));
        
        % 变异标准差参数处理
        auto_mutation = get(findobj(param_fig, 'Tag', 'auto_mutation_checkbox'), 'Value');
        if auto_mutation
            sigma_x = -1; % 标记为自动计算
            sigma_y = -1; % 标记为自动计算
        else
            sigma_x = str2double(get(sigma_x_edit, 'String'));
            sigma_y = str2double(get(sigma_y_edit, 'String'));
        end
        
        % 多样性阈值参数处理
        auto_diversity = get(findobj(param_fig, 'Tag', 'auto_diversity_checkbox'), 'Value');
        if auto_diversity
            distance_threshold = -1; % 标记为自动计算
        else
            distance_threshold = str2double(get(distance_threshold_edit, 'String'));
        end
        
        % 关闭参数设置窗口
        close(param_fig);
        
        % 调用优化算法，传递所有参数
        run_optimization(pop_size, max_generations, crossover_rate, mutation_rate, numModels, elite_count, ...
                        alpha, beta, R, min_thickness, max_thickness, min_boundary_distance, base_offset, ...
                        coverage_weight, uniformity_weight, boundary_penalty_factor, thickness_uniformity_error, ...
                        use_adaptive_layering, adaptive_complexity_factor, overlap_thickness_ratio, ...
                        min_layer_height, max_layer_height, thickness_smooth_weight, ...
                        use_layered_optimization, manual_num_layers, manual_overlap_ratio, layer_generations, final_generations, ...
                        use_parallel, parallel_pool_size, ...
                        target_coverage, models_increment, trigger_generations, min_coverage_improvement, ...
                        user_complexity_factor, use_clustering, ...
                        tournament_size, convergence_threshold, sigma_x, sigma_y, distance_threshold);
    end
end

function run_optimization(pop_size, max_generations, crossover_rate, mutation_rate, numModels, elite_count, ...
                        alpha, beta, R, min_thickness, max_thickness, min_boundary_distance, base_offset, ...
                        coverage_weight, uniformity_weight, boundary_penalty_factor, thickness_uniformity_error, ...
                        use_adaptive_layering, adaptive_complexity_factor, overlap_thickness_ratio, ...
                        min_layer_height, max_layer_height, thickness_smooth_weight, ...
                        use_layered_optimization, manual_num_layers, manual_overlap_ratio, layer_generations, final_generations, ...
                        use_parallel, parallel_pool_size, ...
                        target_coverage, models_increment, trigger_generations, min_coverage_improvement, ...
                        user_complexity_factor, use_clustering, ...
                        tournament_size, convergence_threshold, sigma_x, sigma_y, distance_threshold)

    %% 读取STL文件
    [filename, pathname] = uigetfile({'*.stl','STL Files (*.stl)'},'选择STL文件');
    if isequal(filename,0) || isequal(pathname,0)
        disp('用户取消了文件选择');
        return;
    else
        fullpath = fullfile(pathname, filename);
        disp(['选择的文件: ', fullpath]);
    end
    
    % 读取STL文件
    try
        % 使用MATLAB内置的stlread函数
        TR = stlread(fullpath);
        vertices = TR.Points;
        faces = TR.ConnectivityList;
        
        fprintf('STL文件读取成功\n');
        fprintf('顶点数量: %d\n', size(vertices, 1));
        fprintf('面片数量: %d\n', size(faces, 1));
        
    catch ME
        disp('无法读取STL文件，请确保已安装STL读取工具');
        disp(['错误信息: ', ME.message]);
        return;
    end

    %% STL模型单位检测和自动转换
    [vertices, scale_factor, detected_unit, target_unit] = detectAndConvertSTLUnits(vertices);
    
    % 计算面法向量
    normals = zeros(size(faces,1), 3);
    for i = 1:size(faces, 1)
        v1 = vertices(faces(i,1),:);
        v2 = vertices(faces(i,2),:);
        v3 = vertices(faces(i,3),:);
        
        % 计算面的法向量
        normal = cross(v2-v1, v3-v1);
        len = norm(normal);
        if len > 0
            normals(i,:) = normal / len;
        end
    end
    
    % 计算顶点法向量 (平均相邻面的法向量)
    vertex_normals = zeros(size(vertices, 1), 3);
    vertex_normal_count = zeros(size(vertices, 1), 1);
    
    for i = 1:size(faces, 1)
        for j = 1:3
            vertex_idx = faces(i, j);
            vertex_normals(vertex_idx, :) = vertex_normals(vertex_idx, :) + normals(i, :);
            vertex_normal_count(vertex_idx) = vertex_normal_count(vertex_idx) + 1;
        end
    end
    
    % 归一化顶点法向量
    for i = 1:size(vertex_normals, 1)
        if vertex_normal_count(i) > 0
            vertex_normals(i, :) = vertex_normals(i, :) / vertex_normal_count(i);
            len = norm(vertex_normals(i, :));
            if len > 0
                vertex_normals(i, :) = vertex_normals(i, :) / len;
            end
        end
    end
    
    % 创建数据结构存储模型信息
    stlModel = struct();
    stlModel.vertices = vertices;
    stlModel.faces = faces;
    stlModel.normals = normals;
    stlModel.vertex_normals = vertex_normals;
    stlModel.scale_factor = scale_factor;
    stlModel.detected_unit = detected_unit;
    stlModel.target_unit = target_unit;
    
    % 计算模型的实际底面高度（最小Z值）
    model_z_min = min(vertices(:, 3));
    model_z_max = max(vertices(:, 3));
    stlModel.model_z_min = model_z_min;
    stlModel.model_z_max = model_z_max;
    
    %% 根据模型尺寸自动调整参数
    [R, min_boundary_distance, base_offset, sigma_x, sigma_y, distance_threshold, ...
     min_layer_height, max_layer_height] = autoAdjustParameters(vertices, R, min_boundary_distance, ...
     base_offset, sigma_x, sigma_y, distance_threshold, min_layer_height, max_layer_height);
    
    % 设置底面偏移
    stlModel.base_offset = base_offset;
    
    % 计算实际的有效计算高度
    effective_z_min = model_z_min + base_offset;
    stlModel.effective_z_min = effective_z_min;
    
    fprintf('\n========== 模型信息 ==========\n');
    fprintf('原始单位: %s, 目标单位: %s, 缩放因子: %.6f\n', detected_unit, target_unit, scale_factor);
    fprintf('模型Z轴范围: [%.3f, %.3f] %s\n', model_z_min, model_z_max, target_unit);
    fprintf('有效计算区域: Z >= %.3f %s (底面 + %.3f %s)\n', effective_z_min, target_unit, base_offset, target_unit);
    fprintf('自动调整参数: R=%.2f, 边界距离=%.2f, 底面偏移=%.3f\n', R, min_boundary_distance, base_offset);
    fprintf('================================\n');
    
    % 显示原始模型
    figure('Name', 'STL模型', 'NumberTitle', 'off');
    original_model = patch('Vertices', vertices, 'Faces', faces, ...
          'FaceColor', [0.8 0.8 0.8], 'EdgeColor', 'k', 'EdgeAlpha', 0.2);
    title(['STL模型 (', detected_unit, ' -> ', target_unit, ', 缩放:', num2str(scale_factor, '%.3f'), ')']);
    xlabel(['X /', target_unit]);
    ylabel(['Y /', target_unit]);
    zlabel(['Z /', target_unit]);
    axis equal;
    view(3);
    light('Position',[1 1 1],'Style','infinite');
    lighting gouraud;
    grid on;
    
    % 添加有效计算区域标识线
    hold on;
    bounds = [min(vertices); max(vertices)];
    % 绘制有效计算区域的边界线
    x_line = [bounds(1,1), bounds(2,1), bounds(2,1), bounds(1,1), bounds(1,1)];
    y_line = [bounds(1,2), bounds(1,2), bounds(2,2), bounds(2,2), bounds(1,2)];
    z_line = repmat(effective_z_min, 1, 5);
    plot3(x_line, y_line, z_line, 'r-', 'LineWidth', 2);
    
    % 添加文本标注
    text(bounds(1,1), bounds(1,2), effective_z_min, sprintf('有效计算区域起始: Z=%.3f', effective_z_min), ...
        'Color', 'red', 'FontSize', 12, 'FontWeight', 'bold');
    hold off;

    % 计算模型边界
    modelSize = bounds(2,:) - bounds(1,:);
    
    % 设置喷涂边界 (略小于模型尺寸)
    x_range = [bounds(1,1) + min_boundary_distance, bounds(2,1) - min_boundary_distance];
    y_range = [bounds(1,2) + min_boundary_distance, bounds(2,2) - min_boundary_distance];
    z_range = [bounds(1,3) + min_boundary_distance, bounds(2,3) - min_boundary_distance];
    
    %% 清除之前的并行池并初始化新的并行池
    if use_parallel
        delete(gcp('nocreate'));
        if parallel_pool_size > 0
            parpool('local', parallel_pool_size);
        else
            parpool('local');
        end
        disp('已启用并行计算');
    else
        delete(gcp('nocreate'));
        disp('未启用并行计算');
    end
    
    %% 选择优化策略
    if use_adaptive_layering
        fprintf('使用自适应分层优化策略...\n');
        final_best_individual = adaptiveLayeredOptimization(stlModel, bounds, ...
            adaptive_complexity_factor, overlap_thickness_ratio, min_layer_height, max_layer_height, ...
            thickness_smooth_weight, layer_generations, final_generations, pop_size, numModels, ...
            crossover_rate, mutation_rate, tournament_size, convergence_threshold, sigma_x, sigma_y, ...
            distance_threshold, elite_count, min_boundary_distance, alpha, beta, R, min_thickness, max_thickness, ...
            coverage_weight, uniformity_weight, boundary_penalty_factor, thickness_uniformity_error, ...
            x_range, y_range, z_range, use_parallel, ...
            target_coverage, models_increment, trigger_generations, min_coverage_improvement, ...
            user_complexity_factor);
            
    elseif use_layered_optimization
        fprintf('使用传统分层优化策略...\n');
        final_best_individual = layeredOptimization(stlModel, bounds, manual_num_layers, manual_overlap_ratio, ...
            layer_generations, final_generations, pop_size, numModels, crossover_rate, mutation_rate, ...
            tournament_size, convergence_threshold, sigma_x, sigma_y, distance_threshold, elite_count, ...
            min_boundary_distance, alpha, beta, R, min_thickness, max_thickness, ...
            coverage_weight, uniformity_weight, boundary_penalty_factor, thickness_uniformity_error, ...
            x_range, y_range, z_range, use_parallel, ...
            target_coverage, models_increment, trigger_generations, min_coverage_improvement, ...
            user_complexity_factor, use_clustering);
    else
        fprintf('使用整体优化策略...\n');
        final_best_individual = traditionalOptimization(stlModel, bounds, max_generations, pop_size, numModels, ...
            crossover_rate, mutation_rate, tournament_size, convergence_threshold, sigma_x, sigma_y, ...
            distance_threshold, elite_count, min_boundary_distance, alpha, beta, R, min_thickness, max_thickness, ...
            coverage_weight, uniformity_weight, boundary_penalty_factor, thickness_uniformity_error, ...
            x_range, y_range, z_range, use_parallel, ...
            target_coverage, models_increment, trigger_generations, min_coverage_improvement, ...
            user_complexity_factor);
    end
    
    % 计算最终的厚度分布及各项指标
    fprintf('正在计算最终厚度分布...\n');
    [final_fitness, final_coverage, final_non_uniformity, final_boundary_ratio, thickness_distribution, invalid_count, valid_points, invalid_points, metrics] = ...
        calculateFinalDistribution(final_best_individual, stlModel, alpha, beta, R, ...
        min_thickness, max_thickness, coverage_weight, uniformity_weight, ...
        boundary_penalty_factor, thickness_uniformity_error, min_boundary_distance, bounds);

    % 输出最终结果
    fprintf('\n======= 最终结果 =======\n');
    fprintf('最终适应度: %.4f\n', final_fitness);
    fprintf('加权覆盖率 (有效区域 Z>=%.3f): %.2f%%\n', effective_z_min, final_coverage * 100);
    fprintf('普通覆盖率 (有效区域 Z>=%.3f): %.2f%%\n', effective_z_min, metrics.simple_coverage_ratio * 100);
    fprintf('均匀性指数 (包含无覆盖区域): %.4f (越高越均匀)\n', 1 - final_non_uniformity);
    fprintf('边界点比例: %.2f%%\n', final_boundary_ratio * 100);
    fprintf('平均厚度 (有效区域, 已覆盖): %.2f μm\n', metrics.mean_thickness);
    fprintf('厚度标准差 (有效区域, 所有点): %.2f μm\n', metrics.std_thickness_all);
    fprintf('厚度变异系数 (所有点): %.4f\n', metrics.cv_all);
    fprintf('厚度均匀性误差: %.2f%% (目标: %.2f%%)\n', metrics.max_thickness_error*100, thickness_uniformity_error*100);
    fprintf('厚度均匀性达标率: %.2f%%\n', metrics.thickness_uniformity_ratio*100);
    fprintf('有效沉积模型: %d 个\n', numel(final_best_individual.x) - invalid_count);
    fprintf('无效沉积模型: %d 个\n', invalid_count);

    % 可视化最终结果
visualizeResults(final_best_individual, stlModel, thickness_distribution, metrics, ...
    alpha, beta, R, min_thickness, max_thickness, thickness_uniformity_error, target_coverage);

    %% 保存结果
    save('stl_optimization_results.mat', 'final_best_individual', 'thickness_distribution', 'metrics', 'stlModel');

    %% 输出厚度中心点坐标
    fprintf('\n======= 厚度中心点坐标输出 =======\n');
    if isfield(metrics, 'thickness_centers') && ~isempty(metrics.thickness_centers)
        fprintf('序号 X Y Z (单位: %s)\n', target_unit);
        for i = 1:size(metrics.thickness_centers,1)
            x = metrics.thickness_centers(i,1);
            y = metrics.thickness_centers(i,2);
            z = metrics.thickness_centers(i,3);
            fprintf('%d %f %f %f\n', i, x, y, z);
        end
    else
        fprintf('没有有效厚度中心点坐标可输出。\n');
    end
end

%% 智能STL模型单位自动检测和转换函数
function [converted_vertices, scale_factor, detected_unit, target_unit] = detectAndConvertSTLUnits(vertices)
    % 计算模型的边界框尺寸
    bbox_min = min(vertices);
    bbox_max = max(vertices);
    dimensions = bbox_max - bbox_min;
    max_dimension = max(dimensions);
    min_dimension = min(dimensions);
    avg_dimension = mean(dimensions);
    
    % 计算模型的几何特征
    vertex_count = size(vertices, 1);
    dimension_ratio = max_dimension / max(min_dimension, 1e-10); % 长宽比
    
    % 智能单位检测算法（基于多重特征判断）
    target_unit = 'cm';
    
    % 特征1: 数值范围分析
    if max_dimension < 0.001
        % 极微小尺寸，肯定是微米
        detected_unit = 'μm';
        scale_factor = 1e-4;
        confidence = 0.95;
    elseif max_dimension > 10000
        % 极大数值，很可能是微米或毫米的大模型
        if avg_dimension > 50000
            detected_unit = 'μm';
            scale_factor = 1e-4;
        else
            detected_unit = 'mm';
            scale_factor = 0.1;
        end
        confidence = 0.9;
    elseif max_dimension > 1000
        % 较大数值，很可能是毫米
        detected_unit = 'mm';
        scale_factor = 0.1;
        confidence = 0.85;
    elseif max_dimension > 100
        % 中等数值，可能是毫米
        detected_unit = 'mm';
        scale_factor = 0.1;
        confidence = 0.8;
    elseif max_dimension > 10
        % 较小数值，可能是毫米或厘米
        % 通过顶点密度判断
        volume_estimate = prod(dimensions);
        vertex_density = vertex_count / max(volume_estimate, 1e-10);
        
        if vertex_density > 1000
            % 高顶点密度，可能是毫米单位的精细模型
            detected_unit = 'mm';
            scale_factor = 0.1;
        else
            % 低顶点密度，可能是厘米单位
            detected_unit = 'cm';
            scale_factor = 1.0;
        end
        confidence = 0.75;
    elseif max_dimension > 1
        % 小数值，很可能是厘米
        detected_unit = 'cm';
        scale_factor = 1.0;
        confidence = 0.8;
    elseif max_dimension > 0.1
        % 很小数值，可能是厘米的小模型
        detected_unit = 'cm';
        scale_factor = 1.0;
        confidence = 0.7;
    else
        % 非常小数值，可能是米单位
        detected_unit = 'm';
        scale_factor = 100.0;
        confidence = 0.6;
    end
    
    % 特征2: 工程常识验证
    converted_max = max_dimension * scale_factor;
    
    % 验证转换后的尺寸是否合理（大部分工程模型在0.1cm-200cm之间）
    if converted_max < 0.05 || converted_max > 500
        % 转换结果不合理，重新判断
        if max_dimension > 100
            % 原始数值较大，更可能是毫米
            detected_unit = 'mm';
            scale_factor = 0.1;
        elseif max_dimension < 0.01
            % 原始数值很小，更可能是米
            detected_unit = 'm';
            scale_factor = 100.0;
        else
            % 中等数值，保持厘米
            detected_unit = 'cm';
            scale_factor = 1.0;
        end
        confidence = 0.6;
    end
    
    % 特征3: 最终合理性检查
    final_max = max_dimension * scale_factor;
    final_min = min_dimension * scale_factor;
    
    % 如果最小尺寸过小（<0.01cm），可能单位判断错误
    if final_min < 0.01 && final_max > 10
        % 尺寸跨度过大，重新调整
        if max_dimension > 50
            detected_unit = 'mm';
            scale_factor = 0.1;
        else
            detected_unit = 'cm';
            scale_factor = 1.0;
        end
        confidence = 0.65;
    end
    
    % 应用缩放
    converted_vertices = vertices * scale_factor;
    
    % 计算最终转换后的尺寸
    final_dimensions = dimensions * scale_factor;
    final_max_dim = max_dimension * scale_factor;
    
    % 显示自动检测结果
    fprintf('\n========== STL模型单位自动检测 ==========\n');
    fprintf('原始模型尺寸: %.6f × %.6f × %.6f (文件数值)\n', dimensions(1), dimensions(2), dimensions(3));
    fprintf('自动检测单位: %s (置信度: %.1f%%)\n', detected_unit, confidence*100);
    fprintf('转换到目标单位: %s\n', target_unit);
    fprintf('转换后尺寸: %.3f × %.3f × %.3f %s\n', final_dimensions(1), final_dimensions(2), final_dimensions(3), target_unit);
    fprintf('缩放因子: %.6f\n', scale_factor);
    fprintf('检测依据: 数值范围、顶点密度、工程常识\n');
    
    % 显示检测的详细信息
    fprintf('\n检测分析:\n');
    fprintf('- 最大尺寸: %.6f → %.3f %s\n', max_dimension, final_max_dim, target_unit);
    fprintf('- 顶点数量: %d\n', vertex_count);
    fprintf('- 长宽比: %.2f\n', dimension_ratio);
    
    % 合理性警告
    if final_max_dim < 0.1
        fprintf('⚠️  注意: 转换后模型较小(%.3f %s)，请确认是否为精密零件\n', final_max_dim, target_unit);
    elseif final_max_dim > 200
        fprintf('⚠️  注意: 转换后模型较大(%.3f %s)，请确认是否为大型结构\n', final_max_dim, target_unit);
    else
        fprintf('✅ 转换后尺寸合理，适合喷涂分析\n');
    end
    
    fprintf('========================================\n\n');
    
    % 如果置信度较低，给出提示但不要求用户输入
    if confidence < 0.7
        fprintf('💡 提示: 单位检测置信度较低(%.1f%%)，如果结果不符合预期，\n', confidence*100);
        fprintf('   建议检查STL文件的导出单位设置\n\n');
    end
end

%% 根据模型尺寸自动调整参数函数
function [R, min_boundary_distance, base_offset, sigma_x, sigma_y, distance_threshold, ...
          min_layer_height, max_layer_height] = autoAdjustParameters(vertices, R, min_boundary_distance, ...
          base_offset, sigma_x, sigma_y, distance_threshold, min_layer_height, max_layer_height)
    
    % 计算模型的边界框尺寸
    bbox_min = min(vertices);
    bbox_max = max(vertices);
    dimensions = bbox_max - bbox_min;
    
    % 计算模型的特征尺寸
    characteristic_size = mean(dimensions); % 平均尺寸
    max_dimension = max(dimensions);
    min_dimension = min(dimensions);
    
    % 自动调整有效作用半径R
    if R == -1
        R = characteristic_size * 0.15; % 约为平均尺寸的15%
        R = max(0.5, min(10.0, R)); % 限制在合理范围内
    end
    
    % 自动调整边界距离
    if min_boundary_distance == -1
        min_boundary_distance = max_dimension * 0.05; % 约为最大尺寸的5%
        min_boundary_distance = max(0.2, min(5.0, min_boundary_distance)); % 限制在合理范围内
    end
    
    % 自动调整底面偏移
    if base_offset == -1
        base_offset = min_dimension * 0.01; % 约为最小尺寸的1%
        base_offset = max(0.01, min(0.5, base_offset)); % 限制在合理范围内
    end
    
    % 自动调整变异标准差
    if sigma_x == -1
        sigma_x = characteristic_size * 0.08; % 约为平均尺寸的8%
        sigma_x = max(0.5, min(3.0, sigma_x)); % 限制在合理范围内
    end
    
    if sigma_y == -1
        sigma_y = sigma_x; % 与X方向保持一致
    end
    
    % 自动调整多样性距离阈值
    if distance_threshold == -1
        distance_threshold = R * 0.8; % 约为作用半径的80%
    end
    
    % 自动调整分层高度
    if min_layer_height == -1
        min_layer_height = max_dimension * 0.15; % 约为最大尺寸的15%
        min_layer_height = max(1.0, min(8.0, min_layer_height)); % 限制在合理范围内
    end
    
    if max_layer_height == -1
        max_layer_height = min_layer_height * 2; % 最大层高度为最小层高度的2倍
        max_layer_height = max(2.0, min(15.0, max_layer_height)); % 限制在合理范围内
    end
    
    fprintf('========== 参数自动调整 ==========\n');
    fprintf('模型特征尺寸: %.3f cm (平均), %.3f cm (最大), %.3f cm (最小)\n', ...
        characteristic_size, max_dimension, min_dimension);
    fprintf('自动调整的参数:\n');
    fprintf('  - 有效作用半径R: %.2f cm\n', R);
    fprintf('  - 边界距离: %.2f cm\n', min_boundary_distance);
    fprintf('  - 底面偏移: %.3f cm\n', base_offset);
    fprintf('  - 变异标准差: σx=%.2f, σy=%.2f\n', sigma_x, sigma_y);
    fprintf('  - 多样性距离阈值: %.2f cm\n', distance_threshold);
    fprintf('  - 层高度范围: [%.2f, %.2f] cm\n', min_layer_height, max_layer_height);
    fprintf('================================\n');
end

%% 自适应分层优化主函数（改进稳定性）
function final_best_individual = adaptiveLayeredOptimization(stlModel, bounds, ...
    adaptive_complexity_factor, overlap_thickness_ratio, min_layer_height, max_layer_height, ...
    thickness_smooth_weight, layer_generations, final_generations, pop_size, numModels, ...
    crossover_rate, mutation_rate, tournament_size, convergence_threshold, sigma_x, sigma_y, ...
    distance_threshold, elite_count, min_boundary_distance, alpha, beta, R, min_thickness, max_thickness, ...
    coverage_weight, uniformity_weight, boundary_penalty_factor, thickness_uniformity_error, ...
    x_range, y_range, z_range, use_parallel, ...
    target_coverage, models_increment, trigger_generations, min_coverage_improvement, ...
    user_complexity_factor)
    
    fprintf('开始自适应分层分析...\n');
    
    % 计算自适应分层参数
    [num_layers, layer_heights, overlap_regions] = calculateAdaptiveLayering(stlModel, bounds, ...
        alpha, beta, R, adaptive_complexity_factor, overlap_thickness_ratio, ...
        min_layer_height, max_layer_height);
    
    fprintf('自适应分层结果: %d 层\n', num_layers);
    for i = 1:num_layers
        fprintf('第 %d 层高度: %.2f cm\n', i, layer_heights(i));
    end
    
    % 如果numModels是自动计算模式（≤0），则自动计算
    if numModels <= 0
        numModels = calculate_optimal_model_count(stlModel, bounds, alpha, beta, R, min_thickness, max_thickness, user_complexity_factor);
        fprintf('自动计算沉积模型初始数量: %d\n', numModels);
    end
    
    % 执行自适应分层优化
    final_best_individual = executeAdaptiveLayeredOptimization(stlModel, bounds, num_layers, layer_heights, overlap_regions, ...
        thickness_smooth_weight, layer_generations, final_generations, pop_size, numModels, ...
        crossover_rate, mutation_rate, tournament_size, convergence_threshold, sigma_x, sigma_y, ...
        distance_threshold, elite_count, min_boundary_distance, alpha, beta, R, min_thickness, max_thickness, ...
        coverage_weight, uniformity_weight, boundary_penalty_factor, thickness_uniformity_error, ...
        x_range, y_range, z_range, use_parallel, ...
        target_coverage, models_increment, trigger_generations, min_coverage_improvement);
end

%% 计算自适应分层参数
function [num_layers, layer_heights, overlap_regions] = calculateAdaptiveLayering(stlModel, bounds, ...
    alpha, beta, R, adaptive_complexity_factor, overlap_thickness_ratio, ...
    min_layer_height, max_layer_height)
    
    vertices = stlModel.vertices;
    vertex_normals = stlModel.vertex_normals;
    
    % 计算模型总高度
    total_height = bounds(2,3) - bounds(1,3);
    
    % 计算有效厚度衰减距离（厚度衰减到最大值的overlap_thickness_ratio时的距离）
    if beta > 1
        effective_distance = R * sqrt(1 - overlap_thickness_ratio^(1/(beta-1)));
    else
        effective_distance = R * 0.7; % 默认值
    end
    
    % 基本层高度（基于有效距离的两倍）
    base_layer_height = 2 * effective_distance;
    
    % 根据模型复杂度调整层高度
    complexity_factor = calculate_simplified_complexity(stlModel) * adaptive_complexity_factor;
    adjusted_layer_height = base_layer_height / complexity_factor;
    
    % 限制在最小和最大层高度之间
    adjusted_layer_height = max(min_layer_height, min(max_layer_height, adjusted_layer_height));
    
    % 计算层数
    num_layers = ceil(total_height / adjusted_layer_height);
    num_layers = max(1, num_layers); % 至少1层
    
    % 计算实际的每层高度
    if num_layers == 1
        layer_heights = total_height;
        overlap_regions = [];
    else
        % 基础层高度
        base_height = total_height / num_layers;
        
        % 为每层分配高度（考虑复杂度变化）
        layer_heights = zeros(num_layers, 1);
        z_positions = linspace(bounds(1,3), bounds(2,3), num_layers+1);
        
        for i = 1:num_layers
            % 计算该层的复杂度
            layer_z_min = z_positions(i);
            layer_z_max = z_positions(i+1);
            layer_vertices_idx = find(vertices(:,3) >= layer_z_min & vertices(:,3) <= layer_z_max);
            
            if ~isempty(layer_vertices_idx)
                layer_complexity = calculate_layer_complexity(vertices(layer_vertices_idx,:), vertex_normals(layer_vertices_idx,:));
            else
                layer_complexity = 1.0;
            end
            
            % 根据复杂度调整该层高度
            layer_heights(i) = base_height * (1 + 0.3 * (layer_complexity - 1));
        end
        
        % 标准化层高度使总和等于总高度
        layer_heights = layer_heights * (total_height / sum(layer_heights));
        
        % 计算重叠区域
        overlap_regions = calculateOverlapRegions(layer_heights, effective_distance, bounds(1,3));
    end
    
    fprintf('自适应分层计算完成:\n');
    fprintf('- 有效衰减距离: %.2f cm\n', effective_distance);
    fprintf('- 基础层高度: %.2f cm\n', base_layer_height);
    fprintf('- 复杂度调整后层高度: %.2f cm\n', adjusted_layer_height);
    fprintf('- 计算层数: %d\n', num_layers);
end

%% 计算层复杂度
function complexity = calculate_layer_complexity(layer_vertices, layer_vertex_normals)
    if size(layer_vertices, 1) < 10
        complexity = 1.0;
        return;
    end
    
    % 计算法向量方差
    variance_xyz = var(layer_vertex_normals);
    total_variance = sum(variance_xyz);
    
    % 计算曲率指标
    curvature_factor = 1.0 + min(0.5, total_variance * 2);
    
    complexity = curvature_factor;
end

%% 计算重叠区域
function overlap_regions = calculateOverlapRegions(layer_heights, effective_distance, z_min)
    num_layers = length(layer_heights);
    overlap_regions = [];
    
    if num_layers <= 1
        return;
    end
    
    % 计算每层的Z位置
    z_positions = zeros(num_layers + 1, 1);
    z_positions(1) = z_min;
    for i = 1:num_layers
        z_positions(i+1) = z_positions(i) + layer_heights(i);
    end
    
    % 计算重叠区域
    overlap_regions = struct('layer1', {}, 'layer2', {}, 'z_min', {}, 'z_max', {}, 'overlap_distance', {});
    
    for i = 1:num_layers-1
        % 计算第i层和第i+1层的重叠区域
        layer1_z_max = z_positions(i+1);
        layer2_z_min = z_positions(i+1);
        
        % 重叠区域的大小基于有效距离
        option1 = effective_distance;
        option2 = layer_heights(i) * 0.4;
        option3 = layer_heights(i+1) * 0.4;
        overlap_size = min([option1, option2, option3]);
        
        overlap_z_min = layer1_z_max - overlap_size/2;
        overlap_z_max = layer2_z_min + overlap_size/2;
        
        overlap_regions(i).layer1 = i;
        overlap_regions(i).layer2 = i+1;
        overlap_regions(i).z_min = overlap_z_min;
        overlap_regions(i).z_max = overlap_z_max;
        overlap_regions(i).overlap_distance = overlap_size;
    end
end

%% 执行自适应分层优化（改进稳定性）
function final_best_individual = executeAdaptiveLayeredOptimization(stlModel, bounds, num_layers, layer_heights, overlap_regions, ...
    thickness_smooth_weight, layer_generations, final_generations, pop_size, numModels, ...
    crossover_rate, mutation_rate, tournament_size, convergence_threshold, sigma_x, sigma_y, ...
    distance_threshold, elite_count, min_boundary_distance, alpha, beta, R, min_thickness, max_thickness, ...
    coverage_weight, uniformity_weight, boundary_penalty_factor, thickness_uniformity_error, ...
    x_range, y_range, z_range, use_parallel, ...
    target_coverage, models_increment, trigger_generations, min_coverage_improvement)
    
    % 获取顶点数据
    vertices = stlModel.vertices;
    vertex_normals = stlModel.vertex_normals;
    
    % 计算每层的Z范围
    z_min = bounds(1,3);
    z_positions = zeros(num_layers + 1, 1);
    z_positions(1) = z_min;
    for i = 1:num_layers
        z_positions(i+1) = z_positions(i) + layer_heights(i);
    end
    
    % 创建分层结果存储变量
    layer_best_individuals = cell(num_layers, 1);
    layer_models = cell(num_layers, 1);
    
    % 创建主进度窗口
    progress_fig = figure('Name', '自适应分层优化进度', 'Position', [300, 300, 600, 200]);
    prog_ax = axes('Parent', progress_fig, 'Position', [0.1, 0.4, 0.8, 0.4]);
    prog_bar = plot(prog_ax, [0 num_layers+1], [0 1], 'b-', 'LineWidth', 1);
    hold(prog_ax, 'on');
    prog_points = plot(prog_ax, 0, 0, 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
    title(prog_ax, '自适应分层优化进度');
    xlim(prog_ax, [0 num_layers+1]);
    ylim(prog_ax, [0 1]);
    xlabel(prog_ax, '层');
    ylabel(prog_ax, '完成度');
    set(prog_ax, 'XTick', 1:num_layers+1);
    set(prog_ax, 'XTickLabel', [arrayfun(@(x) sprintf('层%d', x), 1:num_layers, 'UniformOutput', false), {'整体优化'}]);
    grid(prog_ax, 'on');
    
    % 进度文本
    progress_text = uicontrol('Parent', progress_fig, 'Style', 'text', ...
                            'Position', [150, 30, 300, 30], ...
                            'String', '准备开始自适应分层优化...', ...
                            'FontSize', 12);
    
    % 智能分配沉积模型数量到各层
    models_per_layer = distributeModelsToLayers(stlModel, bounds, num_layers, z_positions, numModels);
    
    fprintf('自适应分配沉积模型数量: ');
    total_allocated = sum(models_per_layer);
    for layer = 1:num_layers
        fprintf('层%d: %d个 (%.1f%%), ', layer, models_per_layer(layer), 100*models_per_layer(layer)/total_allocated);
    end
    fprintf('总计: %d个\n', total_allocated);
    
    % 第一步：从底层到顶层按顺序优化
    fprintf('开始自适应分层优化，共 %d 层...\n', num_layers);
    all_spray_points = struct('x', [], 'y', [], 'z', [], 'direction', []);
    overlap_thickness_maps = cell(length(overlap_regions), 1);
    
    for layer = 1:num_layers
        % 更新进度显示
        set(progress_text, 'String', sprintf('正在优化第 %d/%d 层...', layer, num_layers));
        
        % 计算当前层的Z范围（包括与相邻层的重叠）
        layer_z_min = z_positions(layer);
        layer_z_max = z_positions(layer + 1);
        
        % 检查是否有重叠区域
        has_bottom_overlap = false;
        has_top_overlap = false;
        bottom_overlap_info = [];
        top_overlap_info = [];
        
        for i = 1:length(overlap_regions)
            if overlap_regions(i).layer2 == layer
                has_bottom_overlap = true;
                bottom_overlap_info = overlap_regions(i);
                layer_z_min = min(layer_z_min, overlap_regions(i).z_min);
            end
            if overlap_regions(i).layer1 == layer
                has_top_overlap = true;
                top_overlap_info = overlap_regions(i);
                layer_z_max = max(layer_z_max, overlap_regions(i).z_max);
            end
        end
        
        % 筛选当前层的顶点
        layer_vertex_indices = find(vertices(:,3) >= layer_z_min & vertices(:,3) <= layer_z_max);
        
        if isempty(layer_vertex_indices)
            warning('第 %d 层没有顶点，请检查分层参数', layer);
            continue;
        end
        
        % 创建当前层的模型
        layer_model = stlModel;
        layer_model.layer_vertices = vertices(layer_vertex_indices, :);
        layer_model.layer_vertex_normals = vertex_normals(layer_vertex_indices, :);
        layer_model.layer_vertex_indices = layer_vertex_indices;
        layer_model.has_bottom_overlap = has_bottom_overlap;
        layer_model.has_top_overlap = has_top_overlap;
        layer_model.bottom_overlap_info = bottom_overlap_info;
        layer_model.top_overlap_info = top_overlap_info;
        
        % 如果有下层重叠，加载下层厚度分布
        if has_bottom_overlap && layer > 1
            for j = 1:length(overlap_regions)
                if overlap_regions(j).layer2 == layer && j <= length(overlap_thickness_maps)
                    layer_model.overlap_bottom_thickness = overlap_thickness_maps{j};
                    break;
                end
            end
        end
        
        % 设置当前层的边界
        layer_bounds = [min(layer_model.layer_vertices); max(layer_model.layer_vertices)];
        
        % 使用预分配的沉积模型数量
        layer_num_models = models_per_layer(layer);
        
        fprintf('第 %d 层: Z范围=[%.2f, %.2f], 顶点数=%d, 分配沉积模型数=%d\n', ...
            layer, layer_z_min, layer_z_max, length(layer_vertex_indices), layer_num_models);
        
        % 调整当前层的范围
        layer_x_range = [max(x_range(1), layer_bounds(1,1) + min_boundary_distance), ...
                         min(x_range(2), layer_bounds(2,1) - min_boundary_distance)];
        layer_y_range = [max(y_range(1), layer_bounds(1,2) + min_boundary_distance), ...
                         min(y_range(2), layer_bounds(2,2) - min_boundary_distance)];
        layer_z_range = [max(z_range(1), layer_bounds(1,3) + min_boundary_distance), ...
                         min(z_range(2), layer_bounds(2,3) - min_boundary_distance)];
        
        % 为当前层创建优化图窗口
        layer_fig = figure('Name', sprintf('第 %d 层优化进度', layer), 'Position', [900, 300, 500, 300]);
        layer_ax = axes('Parent', layer_fig);
        layer_plot = plot(layer_ax, 0, 0, 'b-', 'LineWidth', 2);
        xlabel(layer_ax, '代数');
        ylabel(layer_ax, '适应度值');
        title(layer_ax, sprintf('第 %d 层最佳适应度进度', layer));
        grid(layer_ax, 'on');
        hold(layer_ax, 'on');
        
        % 添加覆盖率曲线
        coverage_plot = plot(layer_ax, 0, 0, 'r-', 'LineWidth', 1);
        legend(layer_ax, '适应度', '覆盖率');
        
        % 优化当前层（使用改进的稳定优化函数）
        [layer_best_individual, layer_best_fitness_history, layer_coverage_history, layer_thickness_map] = ...
            optimizeLayerStable(layer_model, layer_bounds, ...
            layer_generations, pop_size, layer_num_models, crossover_rate, mutation_rate, ...
            tournament_size, convergence_threshold, sigma_x, sigma_y, distance_threshold, elite_count, ...
            min_boundary_distance, alpha, beta, R, min_thickness, max_thickness, ...
            coverage_weight, uniformity_weight, boundary_penalty_factor, thickness_uniformity_error, ...
            thickness_smooth_weight, layer_x_range, layer_y_range, layer_z_range, use_parallel, ...
            layer_plot, coverage_plot, target_coverage, models_increment, trigger_generations, min_coverage_improvement);
        
        % 存储当前层的结果
        layer_best_individuals{layer} = layer_best_individual;
        layer_models{layer} = layer_model;
        
        % 如果有顶部重叠区域，保存重叠区域的厚度分布
        if has_top_overlap
            for j = 1:length(overlap_regions)
                if overlap_regions(j).layer1 == layer
                    % 计算重叠区域的厚度分布
                    overlap_z_min = overlap_regions(j).z_min;
                    overlap_z_max = overlap_regions(j).z_max;
                    overlap_vertices_idx = find(vertices(:,3) >= overlap_z_min & vertices(:,3) <= overlap_z_max);
                    
                    if ~isempty(overlap_vertices_idx)
                        [~, loc_overlap] = ismember(overlap_vertices_idx, layer_vertex_indices);
                        valid_indices = loc_overlap > 0;
                        
                        if any(valid_indices)
                            overlap_thickness = layer_thickness_map(loc_overlap(valid_indices));
                            overlap_thickness_maps{j} = overlap_thickness;
                        end
                    end
                    break;
                end
            end
        end
        
        % 关闭层优化窗口
        close(layer_fig);
        
        % 更新总进度
        set(prog_points, 'XData', layer, 'YData', 1);
        drawnow;
        
        % 将当前层的最佳个体添加到总体结果中
        if isempty(all_spray_points.x)
            all_spray_points.x = layer_best_individual.x;
            all_spray_points.y = layer_best_individual.y;
            all_spray_points.z = layer_best_individual.z;
            all_spray_points.direction = layer_best_individual.direction;
        else
            all_spray_points.x = [all_spray_points.x, layer_best_individual.x];
            all_spray_points.y = [all_spray_points.y, layer_best_individual.y];
            all_spray_points.z = [all_spray_points.z, layer_best_individual.z];
            all_spray_points.direction = [all_spray_points.direction; layer_best_individual.direction];
        end
    end
    
    % 第二步：整合所有层的结果
    fprintf('\n整合所有层结果，进行最终整体优化...\n');
    set(progress_text, 'String', '开始最终整体优化...');
    
    % 创建整体优化图窗口
    final_fig = figure('Name', '最终整体优化进度', 'Position', [900, 600, 600, 400]);
    final_ax = axes('Parent', final_fig);
    final_plot = plot(final_ax, 0, 0, 'b-', 'LineWidth', 2);
    xlabel(final_ax, '代数');
    ylabel(final_ax, '适应度值');
    title(final_ax, '最终整体优化适应度进度');
    grid(final_ax, 'on');
    hold(final_ax, 'on');
    
    % 添加覆盖率曲线
    final_coverage_plot = plot(final_ax, 0, 0, 'r-', 'LineWidth', 1);
    legend(final_ax, '适应度', '覆盖率');
    
    % 进行整体优化（使用改进的稳定优化函数）
    final_best_individual = finalOptimizationStable(stlModel, bounds, final_generations, pop_size, numModels, ...
        crossover_rate, mutation_rate, tournament_size, convergence_threshold, sigma_x, sigma_y, ...
        distance_threshold, elite_count, min_boundary_distance, alpha, beta, R, min_thickness, max_thickness, ...
        coverage_weight, uniformity_weight, boundary_penalty_factor, thickness_uniformity_error, ...
        x_range, y_range, z_range, use_parallel, all_spray_points, final_plot, final_coverage_plot, ...
        target_coverage, models_increment, trigger_generations, min_coverage_improvement);
    
    % 更新总进度
    set(prog_points, 'XData', [1:num_layers, num_layers+1], 'YData', ones(1, num_layers+1));
    set(progress_text, 'String', '自适应分层优化完成!');
    drawnow;
    
    % 关闭进度窗口
    pause(1);
    close(progress_fig);
    close(final_fig);
end

%% 智能分配沉积模型数量到各层
function models_per_layer = distributeModelsToLayers(stlModel, bounds, num_layers, z_positions, total_models)
    vertices = stlModel.vertices;
    vertex_normals = stlModel.vertex_normals;
    
    models_per_layer = zeros(num_layers, 1);
    layer_weights = zeros(num_layers, 1);
    
    % 计算每层的权重（基于体积、复杂度、表面积）
    for layer = 1:num_layers
        layer_z_min = z_positions(layer);
        layer_z_max = z_positions(layer + 1);
        
        % 筛选当前层的顶点
        layer_vertex_indices = find(vertices(:,3) >= layer_z_min & vertices(:,3) <= layer_z_max);
        
        if ~isempty(layer_vertex_indices)
            layer_vertices = vertices(layer_vertex_indices, :);
            layer_normals = vertex_normals(layer_vertex_indices, :);
            
            % 计算层的体积权重
            layer_bounds = [min(layer_vertices); max(layer_vertices)];
            layer_volume = prod(layer_bounds(2,:) - layer_bounds(1,:));
            
            % 计算层的复杂度权重
            layer_complexity = calculate_layer_complexity(layer_vertices, layer_normals);
            
            % 计算层的表面积权重（顶点数量近似）
            surface_area_weight = length(layer_vertex_indices) / size(vertices, 1);
            
            % 综合权重：40%体积 + 30%复杂度 + 30%表面积
            layer_weights(layer) = 0.4 * layer_volume + 0.3 * layer_complexity + 0.3 * surface_area_weight;
        else
            layer_weights(layer) = 0.1; % 最小权重
        end
    end
    
    % 归一化权重并分配模型数量
    total_weight = sum(layer_weights);
    if total_weight > 0
        for layer = 1:num_layers
            models_per_layer(layer) = max(5, round(total_models * layer_weights(layer) / total_weight));
        end
    else
        % 均匀分配
        base_models = floor(total_models / num_layers);
        remainder = total_models - base_models * num_layers;
        models_per_layer(:) = base_models;
        models_per_layer(1:remainder) = models_per_layer(1:remainder) + 1;
    end
    
    % 确保总和等于目标数量
    current_total = sum(models_per_layer);
    if current_total ~= total_models
        diff = total_models - current_total;
        if diff > 0
            % 需要增加，分配给权重最大的层
            [~, max_idx] = max(layer_weights);
            models_per_layer(max_idx) = models_per_layer(max_idx) + diff;
        else
            % 需要减少，从权重最小的层减少
            while diff < 0 && any(models_per_layer > 5)
                [~, min_idx] = min(layer_weights .* (models_per_layer > 5));
                models_per_layer(min_idx) = models_per_layer(min_idx) - 1;
                diff = diff + 1;
            end
        end
    end
end

%% 改进的稳定层优化函数（增强稳定性和收敛性）
function [best_individual, best_fitness_history, coverage_history, thickness_map] = ...
    optimizeLayerStable(layer_model, layer_bounds, ...
    max_generations, pop_size, init_numModels, crossover_rate, mutation_rate, ...
    tournament_size, convergence_threshold, sigma_x, sigma_y, distance_threshold, elite_count, ...
    min_boundary_distance, alpha, beta, R, min_thickness, max_thickness, ...
    coverage_weight, uniformity_weight, boundary_penalty_factor, thickness_uniformity_error, ...
    thickness_smooth_weight, x_range, y_range, z_range, use_parallel, fitness_plot, coverage_plot, ...
    target_coverage, models_increment, trigger_generations, min_coverage_improvement)
    
    % 初始化种群
    fprintf('初始化稳定层优化种群...\n');
    numModels = init_numModels;
    population = improvedPopulationInitializationLayer(pop_size, numModels, layer_model, ...
        x_range, y_range, z_range, layer_bounds, min_boundary_distance);
    
    % 预分配记录数组
    best_fitness_history = zeros(1, max_generations);
    coverage_history = zeros(1, max_generations);
    best_individual_history = cell(1, max_generations);
    
    % 改进的主循环参数（增强稳定性）
    unchanged_generations = 0;
    stagnation_generations = 0;
    last_best_fitness = -inf;
    last_best_coverage = 0;
    last_model_increase_gen = 0;
    convergence_state = struct('is_converged', false, 'stable_generations', 0);
    
    % 稳定性参数（更严格的判断标准）
    fitness_improvement_threshold = convergence_threshold;
    coverage_improvement_threshold = min_coverage_improvement;
    convergence_patience = 100; % 收敛后的耐心等待代数
    model_increase_cooldown = 100; % 模型增加后的冷却期
    
    for gen = 1:max_generations
        tic;
        
        % 计算适应度 - 使用稳定的评估函数
        fitness = zeros(1, pop_size);
        coverage_values = zeros(1, pop_size);
        uniformity_values = zeros(1, pop_size);
        boundary_points_values = zeros(1, pop_size);
        thickness_error_values = zeros(1, pop_size);
        
        if use_parallel
            parfor i = 1:pop_size
                [fitness(i), coverage_values(i), uniformity_values(i), boundary_points_values(i), thickness_error_values(i)] = ...
                    calculateStableFitness(population(i), layer_model, alpha, beta, R, ...
                    min_thickness, max_thickness, coverage_weight, uniformity_weight, ...
                    boundary_penalty_factor, thickness_uniformity_error, thickness_smooth_weight, ...
                    min_boundary_distance, layer_bounds, gen, max_generations);
            end
        else
            for i = 1:pop_size
                [fitness(i), coverage_values(i), uniformity_values(i), boundary_points_values(i), thickness_error_values(i)] = ...
                    calculateStableFitness(population(i), layer_model, alpha, beta, R, ...
                    min_thickness, max_thickness, coverage_weight, uniformity_weight, ...
                    boundary_penalty_factor, thickness_uniformity_error, thickness_smooth_weight, ...
                    min_boundary_distance, layer_bounds, gen, max_generations);
            end
        end
        
        % 找出最佳个体
        [current_best_fitness, best_idx] = max(fitness);
        best_fitness_history(gen) = current_best_fitness;
        best_individual_history{gen} = population(best_idx);
        gen_best_coverage = coverage_values(best_idx);
        coverage_history(gen) = gen_best_coverage;
        
        % 更新图表
        set(fitness_plot, 'XData', 1:gen, 'YData', best_fitness_history(1:gen));
        set(coverage_plot, 'XData', 1:gen, 'YData', coverage_history(1:gen)*100);
        drawnow;
        
        % 改进的收敛检查（更严格）
        fitness_improved = (current_best_fitness - last_best_fitness) >= fitness_improvement_threshold;
        coverage_improved = (gen_best_coverage - last_best_coverage) >= coverage_improvement_threshold;
        
        if fitness_improved || coverage_improved
            unchanged_generations = 0;
            stagnation_generations = 0;
            convergence_state.stable_generations = 0;
            convergence_state.is_converged = false;
        else
            unchanged_generations = unchanged_generations + 1;
            if gen_best_coverage < target_coverage * 1
                stagnation_generations = stagnation_generations + 1;
            end
            
            % 检查是否达到收敛状态
            if unchanged_generations >= convergence_patience && gen_best_coverage >= target_coverage * 0.9
                convergence_state.stable_generations = convergence_state.stable_generations + 1;
                if convergence_state.stable_generations >= 50
                    convergence_state.is_converged = true;
                end
            end
        end
        
        % 状态报告
        if mod(gen, 20) == 0
        if convergence_state.is_converged
    convergence_str = '是';
else
    convergence_str = '否';
end

fprintf('层优化: 代 %d - 适应度: %.4f, 覆盖率: %.2f%%, 厚度误差: %.2f%%, 停滞: %d代, 收敛: %s\n', ...
    gen, current_best_fitness, gen_best_coverage*100, thickness_error_values(best_idx)*100, unchanged_generations, ...
    convergence_str);
        end
        
        % 改进的动态模型数量调整逻辑（更保守）
        target_reached = (gen_best_coverage >= target_coverage);
        cooldown_passed = (gen - last_model_increase_gen) >= model_increase_cooldown;
        
        if convergence_state.is_converged && target_reached
            % 已收敛且达到目标，提前退出
            fprintf('层优化在第 %d 代收敛（目标已达到，适应度稳定）\n', gen);
            break;
        elseif target_reached && unchanged_generations >= trigger_generations * 1.5
            % 已达到目标但很久没有改进，也可以考虑退出
            fprintf('层优化在第 %d 代准收敛（目标已达到，长期无改进）\n', gen);
            break;
        elseif ~target_reached && stagnation_generations >= trigger_generations && cooldown_passed
            % 未达到目标且长期停滞，考虑增加模型
            best_individual_base = population(best_idx);
            old_numModels = numModels;
            numModels = numModels + models_increment;
            
            fprintf('层优化: 第 %d 代，增加沉积模型数量 %d -> %d (覆盖率: %.2f%%)\n', ...
                gen, old_numModels, numModels, gen_best_coverage*100);
            
            % 保留优秀基因，只扩展新个体
            expanded_best = expandIndividualWithModels(best_individual_base, models_increment, ...
                layer_model, x_range, y_range, z_range);
            
            % 重新初始化种群，但保留更多优秀个体（30%而非仅1个）
            elite_preserve_count = min(elite_count * 3, pop_size);
            [~, elite_indices] = sort(fitness, 'descend');
            
            new_population = improvedPopulationInitializationLayer(pop_size, numModels, layer_model, ...
                x_range, y_range, z_range, layer_bounds, min_boundary_distance);
            
            % 扩展精英个体
            for i = 1:elite_preserve_count
                if i == 1
                    new_population(i) = expanded_best; % 最优个体使用扩展版本
                else
                    elite_individual = population(elite_indices(i));
                    new_population(i) = expandIndividualWithModels(elite_individual, models_increment, ...
                        layer_model, x_range, y_range, z_range);
                end
            end
            
            population = new_population;
            stagnation_generations = 0;
            unchanged_generations = 0;
            last_model_increase_gen = gen;
            convergence_state.is_converged = false;
            convergence_state.stable_generations = 0;
        end
        
        if gen == max_generations
            break;
        end
        
        last_best_fitness = current_best_fitness;
        last_best_coverage = gen_best_coverage;
        
        % 改进的遗传算法操作（减少破坏性）
        [~, elite_indices] = sort(fitness, 'descend');
        elite_individuals = population(elite_indices(1:min(elite_count, pop_size)));
        
        % 使用稳定的选择、交叉和变异
        population = stableSelection(population, fitness, numModels);
        offspring_population = stableCrossover(population, fitness, crossover_rate, gen, max_generations);
        mutated_population = stableMutation(offspring_population, fitness, mutation_rate, gen, max_generations, ...
            sigma_x, sigma_y, x_range, y_range, z_range, layer_bounds, min_boundary_distance, layer_model);
        
        % 精英保留
        mutated_population(1:min(elite_count, pop_size)) = elite_individuals;
        population = mutated_population;
        
        toc;
    end
    
    % 获取最优解
    [~, overall_best_idx] = max(best_fitness_history(1:gen));
    best_individual = best_individual_history{overall_best_idx};
    
    % 计算最佳个体的厚度分布
    thickness_map = computeThicknessDistributionForLayer(best_individual, layer_model, alpha, beta, R);
    
    fprintf('层优化完成，最佳适应度: %.4f，覆盖率: %.2f%%，模型数: %d\n', ...
        best_fitness_history(overall_best_idx), coverage_history(overall_best_idx)*100, length(best_individual.x));
end

%% 改进的稳定最终整体优化（增强稳定性）
function final_best_individual = finalOptimizationStable(stlModel, bounds, ...
    max_generations, pop_size, numModels, crossover_rate, mutation_rate, ...
    tournament_size, convergence_threshold, sigma_x, sigma_y, ...
    distance_threshold, elite_count, min_boundary_distance, alpha, beta, R, min_thickness, max_thickness, ...
    coverage_weight, uniformity_weight, boundary_penalty_factor, thickness_uniformity_error, ...
    x_range, y_range, z_range, use_parallel, initial_solution, fitness_plot, coverage_plot, ...
    target_coverage, models_increment, trigger_generations, min_coverage_improvement)
    
    % 确保numModels反映实际使用的沉积模型数量
    actual_numModels = length(initial_solution.x);
    current_numModels = actual_numModels;
    
    % 初始化种群
    fprintf('初始化最终整体优化种群，包含增强稳定控制...\n');
    population = initFinalPopulation(pop_size, current_numModels, stlModel, ...
        x_range, y_range, z_range, bounds, min_boundary_distance, initial_solution);
    
    % 预分配记录数组
    best_fitness_history = zeros(1, max_generations);
    coverage_history = zeros(1, max_generations);
    best_individual_history = cell(1, max_generations);
    
    % 改进的主循环参数（增强稳定性）
    unchanged_generations = 0;
    stagnation_generations = 0;
    last_best_fitness = -inf;
    last_best_coverage = 0;
    last_model_increase_gen = 0;
    convergence_state = struct('is_converged', false, 'stable_generations', 0);
    
    % 稳定性参数（更严格）
    fitness_improvement_threshold = convergence_threshold;
    coverage_improvement_threshold = min_coverage_improvement;
    convergence_patience = 150; % 最终优化需要更多耐心
    model_increase_cooldown = 120; % 更长的冷却期
    max_model_increases = 5; % 限制模型增加次数
    model_increase_count = 0;
    
    for gen = 1:max_generations
        tic;
        
        % 计算适应度 - 使用稳定的评估函数
        fitness = zeros(1, pop_size);
        coverage_values = zeros(1, pop_size);
        uniformity_values = zeros(1, pop_size);
        boundary_points_values = zeros(1, pop_size);
        thickness_error_values = zeros(1, pop_size);
        
        if use_parallel
            parfor i = 1:pop_size
                [fitness(i), coverage_values(i), uniformity_values(i), boundary_points_values(i), thickness_error_values(i)] = ...
                    calculateStableFitnessFull(population(i), stlModel, alpha, beta, R, ...
                    min_thickness, max_thickness, coverage_weight, uniformity_weight, ...
                    boundary_penalty_factor, thickness_uniformity_error, min_boundary_distance, bounds, gen, max_generations);
            end
        else
            for i = 1:pop_size
                [fitness(i), coverage_values(i), uniformity_values(i), boundary_points_values(i), thickness_error_values(i)] = ...
                    calculateStableFitnessFull(population(i), stlModel, alpha, beta, R, ...
                    min_thickness, max_thickness, coverage_weight, uniformity_weight, ...
                    boundary_penalty_factor, thickness_uniformity_error, min_boundary_distance, bounds, gen, max_generations);
            end
        end
        
        % 找出最佳个体
        [current_best_fitness, best_idx] = max(fitness);
        best_fitness_history(gen) = current_best_fitness;
        best_individual_history{gen} = population(best_idx);
        current_best_coverage = coverage_values(best_idx);
        coverage_history(gen) = current_best_coverage;
        
        % 更新图表
        set(fitness_plot, 'XData', 1:gen, 'YData', best_fitness_history(1:gen));
        set(coverage_plot, 'XData', 1:gen, 'YData', coverage_history(1:gen)*100);
        drawnow;
        
        % 改进的收敛检查
        fitness_improved = (current_best_fitness - last_best_fitness) >= fitness_improvement_threshold;
        coverage_improved = (current_best_coverage - last_best_coverage) >= coverage_improvement_threshold;
        
        if fitness_improved || coverage_improved
            unchanged_generations = 0;
            stagnation_generations = 0;
            convergence_state.stable_generations = 0;
            convergence_state.is_converged = false;
        else
            unchanged_generations = unchanged_generations + 1;
            if current_best_coverage < target_coverage * 0.85
                stagnation_generations = stagnation_generations + 1;
            end
            
            % 检查是否达到收敛状态
            if unchanged_generations >= convergence_patience && current_best_coverage >= target_coverage * 0.9
                convergence_state.stable_generations = convergence_state.stable_generations + 1;
                if convergence_state.stable_generations >= 80
                    convergence_state.is_converged = true;
                end
            end
        end
        
        % 改进的动态模型数量调整逻辑（更保守和限制）
        target_reached = (current_best_coverage >= target_coverage);
        cooldown_passed = (gen - last_model_increase_gen) >= model_increase_cooldown;
        can_increase_models = model_increase_count < max_model_increases;
        
        if convergence_state.is_converged && target_reached
            fprintf('最终优化在第 %d 代收敛（目标已达到，适应度稳定）\n', gen);
            break;
        elseif target_reached && unchanged_generations >= trigger_generations * 2
            fprintf('最终优化在第 %d 代准收敛（目标已达到，长期无改进）\n', gen);
            break;
        elseif ~target_reached && stagnation_generations >= trigger_generations && cooldown_passed && can_increase_models
            best_individual_base = population(best_idx);
            old_numModels = current_numModels;
            current_numModels = current_numModels + models_increment;
            model_increase_count = model_increase_count + 1;
            
            fprintf('最终优化: 第 %d 代，增加沉积模型数量 %d -> %d (第%d次增加, 覆盖率: %.2f%%)\n', ...
                gen, old_numModels, current_numModels, model_increase_count, current_best_coverage*100);
            
            expanded_best = expandIndividualWithModels(best_individual_base, models_increment, ...
                stlModel, x_range, y_range, z_range);
            
            % 保留更多精英个体（40%）
            elite_preserve_count = min(round(pop_size * 0.4), pop_size);
            [~, elite_indices] = sort(fitness, 'descend');
            
            new_population = improvedPopulationInitialization(pop_size, current_numModels, stlModel, ...
                x_range, y_range, z_range, bounds, min_boundary_distance);
            
            % 扩展精英个体
            for i = 1:elite_preserve_count
                if i == 1
                    new_population(i) = expanded_best;
                else
                    elite_individual = population(elite_indices(i));
                    new_population(i) = expandIndividualWithModels(elite_individual, models_increment, ...
                        stlModel, x_range, y_range, z_range);
                end
            end
            
            population = new_population;
            stagnation_generations = 0;
            unchanged_generations = 0;
            last_model_increase_gen = gen;
            convergence_state.is_converged = false;
            convergence_state.stable_generations = 0;
        end
        
        if gen == max_generations
            break;
        end
        
        last_best_fitness = current_best_fitness;
        last_best_coverage = current_best_coverage;
        
        % 稳定的遗传算法操作
        [~, elite_indices] = sort(fitness, 'descend');
        elite_individuals = population(elite_indices(1:min(elite_count, pop_size)));
        
        population = stableSelection(population, fitness, current_numModels);
        offspring_population = stableCrossover(population, fitness, crossover_rate, gen, max_generations);
        mutated_population = stableMutation(offspring_population, fitness, mutation_rate, gen, max_generations, ...
            sigma_x, sigma_y, x_range, y_range, z_range, bounds, min_boundary_distance, stlModel);
        
        mutated_population(1:min(elite_count, pop_size)) = elite_individuals;
        population = mutated_population;
        
        toc;
        
        if mod(gen, 30) == 0
          if convergence_state.is_converged
    convergence_str = '是';
else
    convergence_str = '否';
end

fprintf('最终优化第 %d 代 - 适应度: %.4f, 覆盖率: %.2f%%, 厚度误差: %.2f%%, 模型数: %d, 收敛: %s\n', ...
    gen, current_best_fitness, current_best_coverage*100, thickness_error_values(best_idx)*100, ...
    current_numModels, convergence_str);
        end
    end
    
    % 获取最优解
    [~, overall_best_idx] = max(best_fitness_history(1:gen));
    final_best_individual = best_individual_history{overall_best_idx};
    
    fprintf('最终整体优化完成，最佳适应度: %.4f，覆盖率: %.2f%%，模型数: %d\n', ...
        best_fitness_history(overall_best_idx), coverage_history(overall_best_idx)*100, length(final_best_individual.x));
end

%% 传统分层优化函数（保持原有逻辑但增加稳定性）
function final_best_individual = layeredOptimization(stlModel, bounds, num_layers, overlap_ratio, ...
    layer_generations, final_generations, pop_size, numModels, crossover_rate, mutation_rate, ...
    tournament_size, convergence_threshold, sigma_x, sigma_y, distance_threshold, elite_count, ...
    min_boundary_distance, alpha, beta, R, min_thickness, max_thickness, ...
    coverage_weight, uniformity_weight, boundary_penalty_factor, thickness_uniformity_error, ...
    x_range, y_range, z_range, use_parallel, ...
    target_coverage, models_increment, trigger_generations, min_coverage_improvement, ...
    user_complexity_factor, use_clustering)

    % 获取顶点数据
    vertices = stlModel.vertices;
    vertex_normals = stlModel.vertex_normals;
    
    % 计算Z轴范围
    z_min = bounds(1,3);
    z_max = bounds(2,3);
    z_range_total = z_max - z_min;
    
    % 如果numModels是自动计算模式（≤0），则自动计算
    if numModels <= 0
        numModels = calculate_optimal_model_count(stlModel, bounds, alpha, beta, R, min_thickness, max_thickness, user_complexity_factor);
        fprintf('自动计算沉积模型初始数量: %d\n', numModels);
    end
    
    % 创建分层结果存储变量
    layer_best_individuals = cell(num_layers, 1);
    
    % 计算每层的重叠量
    overlap_height = (z_range_total / num_layers) * overlap_ratio;
    layer_heights = (z_range_total - overlap_height) / num_layers;
    
    % 创建主进度窗口
    progress_fig = figure('Name', '传统分层优化进度', 'Position', [300, 300, 600, 200]);
    prog_ax = axes('Parent', progress_fig, 'Position', [0.1, 0.4, 0.8, 0.4]);
    prog_bar = plot(prog_ax, [0 num_layers+1], [0 1], 'b-', 'LineWidth', 1);
    hold(prog_ax, 'on');
    prog_points = plot(prog_ax, 0, 0, 'ro', 'MarkerSize', 8, 'MarkerFaceColor', 'r');
    title(prog_ax, '传统分层优化进度');
    xlim(prog_ax, [0 num_layers+1]);
    ylim(prog_ax, [0 1]);
    xlabel(prog_ax, '层');
    ylabel(prog_ax, '完成度');
    set(prog_ax, 'XTick', 1:num_layers+1);
    set(prog_ax, 'XTickLabel', [arrayfun(@(x) sprintf('层%d', x), 1:num_layers, 'UniformOutput', false), {'整体优化'}]);
    grid(prog_ax, 'on');
    
    % 进度文本
    progress_text = uicontrol('Parent', progress_fig, 'Style', 'text', ...
                            'Position', [150, 30, 300, 30], ...
                            'String', '准备开始传统分层优化...', ...
                            'FontSize', 12);
    
    % 计算每层需要的沉积模型数量
    base_allocation = distributeModelsToLayers(stlModel, bounds, num_layers, ...
        linspace(bounds(1,3), bounds(2,3), num_layers+1), numModels);
    
    fprintf('传统分配沉积模型数量: ');
    total_allocated = sum(base_allocation);
    for layer = 1:num_layers
        fprintf('层%d: %d个 (%.1f%%), ', layer, base_allocation(layer), 100*base_allocation(layer)/total_allocated);
    end
    fprintf('总计: %d个\n', total_allocated);
    
    % 从底层到顶层按顺序优化
    fprintf('开始传统分层优化，共 %d 层...\n', num_layers);
    all_spray_points = struct('x', [], 'y', [], 'z', [], 'direction', []);
    
    for layer = 1:num_layers
        % 更新进度显示
        set(progress_text, 'String', sprintf('正在优化第 %d/%d 层...', layer, num_layers));
        
        % 计算当前层的Z范围
        if layer == 1
            layer_z_min = z_min;
            layer_z_max = z_min + layer_heights + overlap_height;
        elseif layer == num_layers
            layer_z_min = z_min + (layer-1) * layer_heights - overlap_height;
            layer_z_max = z_max;
        else
            layer_z_min = z_min + (layer-1) * layer_heights - overlap_height;
            layer_z_max = z_min + layer * layer_heights + overlap_height;
        end
        
        % 筛选当前层的顶点
        layer_vertex_indices = find(vertices(:,3) >= layer_z_min & vertices(:,3) <= layer_z_max);
        
        if isempty(layer_vertex_indices)
            warning('第 %d 层没有顶点，请检查分层参数', layer);
            continue;
        end
        
        % 创建当前层的模型
        layer_model = stlModel;
        layer_model.layer_vertices = vertices(layer_vertex_indices, :);
        layer_model.layer_vertex_normals = vertex_normals(layer_vertex_indices, :);
        layer_model.layer_vertex_indices = layer_vertex_indices;
        
        % 设置当前层的边界
        layer_bounds = [min(layer_model.layer_vertices); max(layer_model.layer_vertices)];
        
        % 使用预分配的沉积模型数量
        layer_num_models = base_allocation(layer);
        
        fprintf('第 %d 层: Z范围=[%.2f, %.2f], 顶点数=%d, 分配沉积模型数=%d\n', ...
            layer, layer_z_min, layer_z_max, length(layer_vertex_indices), layer_num_models);
        
        % 调整当前层的范围
        layer_x_range = [max(x_range(1), layer_bounds(1,1) + min_boundary_distance), ...
                         min(x_range(2), layer_bounds(2,1) - min_boundary_distance)];
        layer_y_range = [max(y_range(1), layer_bounds(1,2) + min_boundary_distance), ...
                         min(y_range(2), layer_bounds(2,2) - min_boundary_distance)];
        layer_z_range = [max(z_range(1), layer_bounds(1,3) + min_boundary_distance), ...
                         min(z_range(2), layer_bounds(2,3) - min_boundary_distance)];
        
        % 为当前层创建优化图窗口
        layer_fig = figure('Name', sprintf('第 %d 层优化进度', layer), 'Position', [900, 300, 500, 300]);
        layer_ax = axes('Parent', layer_fig);
        layer_plot = plot(layer_ax, 0, 0, 'b-', 'LineWidth', 2);
        xlabel(layer_ax, '代数');
        ylabel(layer_ax, '适应度值');
        title(layer_ax, sprintf('第 %d 层最佳适应度进度', layer));
        grid(layer_ax, 'on');
        hold(layer_ax, 'on');
        
        % 添加覆盖率曲线
        coverage_plot = plot(layer_ax, 0, 0, 'r-', 'LineWidth', 1);
        legend(layer_ax, '适应度', '覆盖率');
        
        % 优化当前层（使用稳定优化函数）
        [layer_best_individual, ~, ~, ~] = ...
            optimizeLayerStable(layer_model, layer_bounds, ...
            layer_generations, pop_size, layer_num_models, crossover_rate, mutation_rate, ...
            tournament_size, convergence_threshold, sigma_x, sigma_y, distance_threshold, elite_count, ...
            min_boundary_distance, alpha, beta, R, min_thickness, max_thickness, ...
            coverage_weight, uniformity_weight, boundary_penalty_factor, thickness_uniformity_error, ...
            10, layer_x_range, layer_y_range, layer_z_range, use_parallel, layer_plot, coverage_plot, ...
            target_coverage, models_increment, trigger_generations, min_coverage_improvement);
        
        % 存储当前层的结果
        layer_best_individuals{layer} = layer_best_individual;
        
        % 关闭层优化窗口
        close(layer_fig);
        
        % 更新总进度
        set(prog_points, 'XData', layer, 'YData', 1);
        drawnow;
        
        % 将当前层的最佳个体添加到总体结果中
        if isempty(all_spray_points.x)
            all_spray_points.x = layer_best_individual.x;
            all_spray_points.y = layer_best_individual.y;
            all_spray_points.z = layer_best_individual.z;
            all_spray_points.direction = layer_best_individual.direction;
        else
            all_spray_points.x = [all_spray_points.x, layer_best_individual.x];
            all_spray_points.y = [all_spray_points.y, layer_best_individual.y];
            all_spray_points.z = [all_spray_points.z, layer_best_individual.z];
            all_spray_points.direction = [all_spray_points.direction; layer_best_individual.direction];
        end
    end
    
    % 合并各层结果，进行整体优化
    fprintf('\n合并各层结果，开始传统整体优化...\n');
    set(progress_text, 'String', '开始最终整体优化...');
    
    % 检查是否需要聚类
    all_points_count = length(all_spray_points.x);
    if all_points_count > numModels && use_clustering
        fprintf('合并后的沉积点数量 (%d) 超过预设值 (%d)，进行聚类...\n', all_points_count, numModels);
        
        % 使用K-means聚类
        combined_points = [all_spray_points.x', all_spray_points.y', all_spray_points.z'];
        try
            [~, centroids] = kmeans(combined_points, numModels);
            
            merged_spray_points = struct('x', [], 'y', [], 'z', [], 'direction', []);
            merged_spray_points.x = centroids(:, 1)';
            merged_spray_points.y = centroids(:, 2)';
            merged_spray_points.z = centroids(:, 3)';
            
            % 为每个聚类中心找到最近的原始点并使用其方向
            merged_spray_points.direction = zeros(numModels, 3);
            for i = 1:numModels
                distances = sqrt(sum((combined_points - centroids(i, :)).^2, 2));
                [~, nearest_idx] = min(distances);
                merged_spray_points.direction(i, :) = all_spray_points.direction(nearest_idx, :);
            end
            fprintf('成功通过K-means聚类将点数减少到 %d\n', numModels);
        catch
            merged_spray_points = all_spray_points;
            fprintf('聚类失败，保留所有点\n');
        end
    else
        merged_spray_points = all_spray_points;
    end
    
    % 创建整体优化图窗口
    final_fig = figure('Name', '最终传统整体优化进度', 'Position', [900, 600, 600, 400]);
    final_ax = axes('Parent', final_fig);
    final_plot = plot(final_ax, 0, 0, 'b-', 'LineWidth', 2);
    xlabel(final_ax, '代数');
    ylabel(final_ax, '适应度值');
    title(final_ax, '最终传统整体优化适应度进度');
    grid(final_ax, 'on');
    hold(final_ax, 'on');
    
    % 添加覆盖率曲线
    final_coverage_plot = plot(final_ax, 0, 0, 'r-', 'LineWidth', 1);
    legend(final_ax, '适应度', '覆盖率');
    
    % 进行整体优化（使用稳定优化函数）
    final_best_individual = finalOptimizationStable(stlModel, bounds, final_generations, pop_size, numModels, ...
        crossover_rate, mutation_rate, tournament_size, convergence_threshold, sigma_x, sigma_y, ...
        distance_threshold, elite_count, min_boundary_distance, alpha, beta, R, min_thickness, max_thickness, ...
        coverage_weight, uniformity_weight, boundary_penalty_factor, thickness_uniformity_error, ...
        x_range, y_range, z_range, use_parallel, merged_spray_points, final_plot, final_coverage_plot, ...
        target_coverage, models_increment, trigger_generations, min_coverage_improvement);
    
    % 更新总进度
    set(prog_points, 'XData', [1:num_layers, num_layers+1], 'YData', ones(1, num_layers+1));
    set(progress_text, 'String', '传统分层优化完成!');
    drawnow;
    
    % 关闭进度窗口
    pause(1);
    close(progress_fig);
    close(final_fig);
end

%% 传统整体优化函数（增加稳定性改进）
function final_best_individual = traditionalOptimization(stlModel, bounds, max_generations, pop_size, numModels, ...
    crossover_rate, mutation_rate, tournament_size, convergence_threshold, sigma_x, sigma_y, ...
    distance_threshold, elite_count, min_boundary_distance, alpha, beta, R, min_thickness, max_thickness, ...
    coverage_weight, uniformity_weight, boundary_penalty_factor, thickness_uniformity_error, ...
    x_range, y_range, z_range, use_parallel, ...
    target_coverage, models_increment, trigger_generations, min_coverage_improvement, ...
    user_complexity_factor)

    % 如果numModels是自动计算模式（≤0），则自动计算
    if numModels <= 0
        numModels = calculate_optimal_model_count(stlModel, bounds, alpha, beta, R, min_thickness, max_thickness, user_complexity_factor);
        fprintf('自动计算沉积模型初始数量: %d\n', numModels);
    end
    
    % 初始化种群
    fprintf('初始化传统整体优化种群...\n');
    population = improvedPopulationInitialization(pop_size, numModels, stlModel, ...
        x_range, y_range, z_range, bounds, min_boundary_distance);
    
    % 创建优化进度监控图
    figure_handle = figure('Name', '传统整体优化进度', 'Position', [300, 300, 800, 400]);
    subplot(1, 2, 1);
    fitness_plot = plot(0, 0, 'b-', 'LineWidth', 2);
    xlabel('代数');
    ylabel('适应度值');
    title('最佳适应度进度');
    grid on;
    
    subplot(1, 2, 2);
    coverage_plot = plot(0, 0, 'r-', 'LineWidth', 2);
    xlabel('代数');
    ylabel('覆盖率 (%)');
    title('覆盖率进度');
    grid on;
    ylim([0, 105]);
    
    % 遗传算法主循环
    fprintf('开始传统遗传算法优化...\n');
    
    best_fitness_history = zeros(1, max_generations);
    coverage_history = zeros(1, max_generations);
    best_individual_history = cell(1, max_generations);
    
    % 改进的稳定性参数
    unchanged_generations = 0;
    stagnation_generations = 0;
    last_best_fitness = -inf;
    last_best_coverage = 0;
    current_numModels = numModels;
    last_model_increase_gen = 0;
    convergence_state = struct('is_converged', false, 'stable_generations', 0);
    
    fitness_improvement_threshold = convergence_threshold;
    coverage_improvement_threshold = min_coverage_improvement;
    convergence_patience = 200;
    model_increase_cooldown = 150;
    max_model_increases = 3; % 传统优化限制更少的模型增加次数
    model_increase_count = 0;
    
    for gen = 1:max_generations
        tic;
        
        % 计算适应度（使用稳定函数）
        fitness = zeros(1, pop_size);
        coverage_values = zeros(1, pop_size);
        uniformity_values = zeros(1, pop_size);
        boundary_points_values = zeros(1, pop_size);
        thickness_error_values = zeros(1, pop_size);
        
        if use_parallel
            parfor i = 1:pop_size
                [fitness(i), coverage_values(i), uniformity_values(i), boundary_points_values(i), thickness_error_values(i)] = ...
                    calculateStableFitnessFull(population(i), stlModel, alpha, beta, R, ...
                    min_thickness, max_thickness, coverage_weight, uniformity_weight, ...
                    boundary_penalty_factor, thickness_uniformity_error, min_boundary_distance, bounds, gen, max_generations);
            end
        else
            for i = 1:pop_size
                [fitness(i), coverage_values(i), uniformity_values(i), boundary_points_values(i), thickness_error_values(i)] = ...
                    calculateStableFitnessFull(population(i), stlModel, alpha, beta, R, ...
                    min_thickness, max_thickness, coverage_weight, uniformity_weight, ...
                    boundary_penalty_factor, thickness_uniformity_error, min_boundary_distance, bounds, gen, max_generations);
            end
        end
        
        % 找出最佳个体
        [current_best_fitness, best_idx] = max(fitness);
        best_fitness_history(gen) = current_best_fitness;
        best_individual_history{gen} = population(best_idx);
        
        current_best_coverage = coverage_values(best_idx);
        coverage_history(gen) = current_best_coverage;
        
        % 更新图表
        set(fitness_plot, 'XData', 1:gen, 'YData', best_fitness_history(1:gen));
        set(coverage_plot, 'XData', 1:gen, 'YData', coverage_history(1:gen)*100);
        drawnow;
        
        % 改进的收敛检查
        fitness_improved = (current_best_fitness - last_best_fitness) >= fitness_improvement_threshold;
        coverage_improved = (current_best_coverage - last_best_coverage) >= coverage_improvement_threshold;
        
        if fitness_improved || coverage_improved
            unchanged_generations = 0;
            stagnation_generations = 0;
            convergence_state.stable_generations = 0;
            convergence_state.is_converged = false;
        else
            unchanged_generations = unchanged_generations + 1;
            if current_best_coverage < target_coverage * 0.85
                stagnation_generations = stagnation_generations + 1;
            end
            
            % 检查是否达到收敛状态
            if unchanged_generations >= convergence_patience && current_best_coverage >= target_coverage * 0.9
                convergence_state.stable_generations = convergence_state.stable_generations + 1;
                if convergence_state.stable_generations >= 100
                    convergence_state.is_converged = true;
                end
            end
        end
        
        if ~mod(gen, 50)
      if convergence_state.is_converged
    convergence_str = '是';
else
    convergence_str = '否';
end

fprintf('第 %d 代 - 适应度: %.4f, 覆盖率: %.2f%%, 厚度误差: %.2f%%, 点数: %d, 停滞: %d代, 收敛: %s\n', ...
    gen, current_best_fitness, current_best_coverage*100, thickness_error_values(best_idx)*100, ...
    current_numModels, unchanged_generations, convergence_str);
        end
        
        % 改进的动态调整逻辑
        target_reached = (current_best_coverage >= target_coverage);
        cooldown_passed = (gen - last_model_increase_gen) >= model_increase_cooldown;
        can_increase_models = model_increase_count < max_model_increases;
        
        if convergence_state.is_converged && target_reached
            fprintf('优化在第 %d 代收敛（目标已达到，适应度稳定）\n', gen);
            break;
        elseif target_reached && unchanged_generations >= trigger_generations * 2
            fprintf('优化在第 %d 代准收敛（目标已达到，长期无改进）\n', gen);
            break;
        elseif ~target_reached && stagnation_generations >= trigger_generations && cooldown_passed && can_increase_models
            best_individual_base = population(best_idx);
            old_numModels = current_numModels;
            current_numModels = current_numModels + models_increment;
            model_increase_count = model_increase_count + 1;
            
            fprintf('优化: 第 %d 代，增加沉积模型数量 %d -> %d (第%d次增加, 覆盖率: %.2f%%)\n', ...
                gen, old_numModels, current_numModels, model_increase_count, current_best_coverage*100);
            
            expanded_best = expandIndividualWithModels(best_individual_base, models_increment, ...
                stlModel, x_range, y_range, z_range);
            
            % 保留精英个体（30%）
            elite_preserve_count = min(round(pop_size * 0.3), pop_size);
            [~, elite_indices] = sort(fitness, 'descend');
            
            new_population = improvedPopulationInitialization(pop_size, current_numModels, stlModel, ...
                x_range, y_range, z_range, bounds, min_boundary_distance);
            
            % 扩展精英个体
            for i = 1:elite_preserve_count
                if i == 1
                    new_population(i) = expanded_best;
                else
                    elite_individual = population(elite_indices(i));
                    new_population(i) = expandIndividualWithModels(elite_individual, models_increment, ...
                        stlModel, x_range, y_range, z_range);
                end
            end
            
            population = new_population;
            stagnation_generations = 0;
            unchanged_generations = 0;
            last_model_increase_gen = gen;
            convergence_state.is_converged = false;
            convergence_state.stable_generations = 0;
        end
        
        if gen == max_generations
            break;
        end
        
        last_best_fitness = current_best_fitness;
        last_best_coverage = current_best_coverage;
        
        % 使用稳定的遗传算法操作
        [~, elite_indices] = sort(fitness, 'descend');
        elite_individuals = population(elite_indices(1:min(elite_count, pop_size)));
        
        population = stableSelection(population, fitness, current_numModels);
        offspring_population = stableCrossover(population, fitness, crossover_rate, gen, max_generations);
        mutated_population = stableMutation(offspring_population, fitness, mutation_rate, gen, max_generations, ...
            sigma_x, sigma_y, x_range, y_range, z_range, bounds, min_boundary_distance, stlModel);
        
        mutated_population(1:min(elite_count, pop_size)) = elite_individuals;
        population = mutated_population;
        
        toc;
    end
    
    % 获取最优解
    [~, overall_best_idx] = max(best_fitness_history(1:gen));
    final_best_individual = best_individual_history{overall_best_idx};
    
    % 关闭进度监控图
    close(figure_handle);
    
    fprintf('传统整体优化完成，最佳适应度: %.4f，覆盖率: %.2f%%\n', ...
        best_fitness_history(overall_best_idx), coverage_history(overall_best_idx)*100);
end

%% ==================== 改进的适应度计算函数（固定权重） ====================

%% 稳定的适应度计算函数（层优化用，固定权重）
function [fitness, coverage, non_uniformity, boundary_points_ratio, thickness_error] = ...
    calculateStableFitness(individual, layer_model, alpha, beta, R, ...
    min_thickness, max_thickness, coverage_weight, uniformity_weight, ...
    boundary_penalty_factor, thickness_uniformity_error, thickness_smooth_weight, ...
    min_boundary_distance, bounds, generation, max_generations)
    
    % 创建临时stlModel结构
    temp_stlModel = struct();
    temp_stlModel.vertices = layer_model.layer_vertices;
    temp_stlModel.vertex_normals = layer_model.layer_vertex_normals;
    
    % 获取有效计算区域的参数
    if isfield(layer_model, 'effective_z_min')
        effective_z_min = layer_model.effective_z_min;
    elseif isfield(layer_model, 'model_z_min') && isfield(layer_model, 'base_offset')
        effective_z_min = layer_model.model_z_min + layer_model.base_offset;
    else
        % 如果没有相关字段，使用默认值
        model_z_min = min(temp_stlModel.vertices(:, 3));
        effective_z_min = model_z_min + 0.1; % 默认0.1cm偏移
    end
    
    % 基本适应度计算（使用固定权重）
    [base_fitness, coverage, non_uniformity, boundary_points_ratio] = calculateStableFitnessCore(...
        individual, temp_stlModel, alpha, beta, R, ...
        min_thickness, max_thickness, ...
        coverage_weight, uniformity_weight, boundary_penalty_factor, min_boundary_distance, bounds, effective_z_min);
    
    % 计算厚度均匀性误差
    thickness = computeThicknessForVertices(individual, temp_stlModel.vertices, temp_stlModel.vertex_normals, alpha, beta, R);
    
    % 只考虑有效区域（Z >= effective_z_min）且有效覆盖的区域
    valid_z_indices = temp_stlModel.vertices(:, 3) >= effective_z_min;
    thickness_valid_z = thickness(valid_z_indices);
    effective_coverage = (thickness_valid_z >= min_thickness) & (thickness_valid_z <= max_thickness);
    
    if sum(effective_coverage) > 0
        covered_thickness = thickness_valid_z(effective_coverage);
        mean_thickness = mean(covered_thickness);
        
        % 计算每个点的相对误差
        relative_errors = abs(covered_thickness - mean_thickness) / max(mean_thickness, min_thickness);
        
        % 计算超出误差阈值的比例
        error_violations = sum(relative_errors > thickness_uniformity_error) / length(relative_errors);
        thickness_error = max(relative_errors); % 最大误差
        
        % 厚度均匀性奖励/惩罚（简化版）
        if error_violations == 0 && thickness_error <= thickness_uniformity_error
            thickness_bonus = 0.1 * (1 - thickness_error / thickness_uniformity_error);
        else
            thickness_penalty = 0.2 * error_violations + 0.1 * max(0, thickness_error - thickness_uniformity_error);
            thickness_bonus = -thickness_penalty;
        end
    else
        thickness_error = 1.0; % 最大误差
        thickness_bonus = -0.2; % 无覆盖惩罚
    end
    
    % 平滑过渡奖励（如果有重叠区域）- 简化版
    smooth_bonus = 0;
    if isfield(layer_model, 'has_bottom_overlap') && layer_model.has_bottom_overlap && ...
       isfield(layer_model, 'overlap_bottom_thickness') && ~isempty(layer_model.overlap_bottom_thickness)
        smooth_bonus = calculateSimpleOverlapSmoothness(individual, layer_model, alpha, beta, R) * thickness_smooth_weight * 0.05;
    end
    
    % 最终适应度
    fitness = base_fitness + thickness_bonus + smooth_bonus;
    fitness = max(0, fitness); % 确保适应度不为负
end

%% 稳定的适应度计算函数（整体优化用，固定权重）
function [fitness, coverage, non_uniformity, boundary_points_ratio, thickness_error] = ...
    calculateStableFitnessFull(individual, stlModel, alpha, beta, R, ...
    min_thickness, max_thickness, coverage_weight, uniformity_weight, ...
    boundary_penalty_factor, thickness_uniformity_error, min_boundary_distance, bounds, generation, max_generations)
    
    % 获取有效计算区域的参数
    if isfield(stlModel, 'effective_z_min')
        effective_z_min = stlModel.effective_z_min;
    elseif isfield(stlModel, 'model_z_min') && isfield(stlModel, 'base_offset')
        effective_z_min = stlModel.model_z_min + stlModel.base_offset;
    else
        % 如果没有相关字段，使用默认值
        model_z_min = min(stlModel.vertices(:, 3));
        effective_z_min = model_z_min + 0.1; % 默认0.1cm偏移
    end
    
    % 基本适应度计算（使用固定权重）
    [base_fitness, coverage, non_uniformity, boundary_points_ratio] = calculateStableFitnessCore(...
        individual, stlModel, alpha, beta, R, ...
        min_thickness, max_thickness, ...
        coverage_weight, uniformity_weight, boundary_penalty_factor, min_boundary_distance, bounds, effective_z_min);
    
    % 计算厚度均匀性误差
    thickness = computeThicknessForVertices(individual, stlModel.vertices, stlModel.vertex_normals, alpha, beta, R);
    
    % 只考虑有效区域（Z >= effective_z_min）且有效覆盖的区域
    valid_z_indices = stlModel.vertices(:, 3) >= effective_z_min;
    thickness_valid_z = thickness(valid_z_indices);
    effective_coverage = (thickness_valid_z >= min_thickness) & (thickness_valid_z <= max_thickness);
    
    if sum(effective_coverage) > 0
        covered_thickness = thickness_valid_z(effective_coverage);
        mean_thickness = mean(covered_thickness);
        
        % 计算每个点的相对误差
        relative_errors = abs(covered_thickness - mean_thickness) / max(mean_thickness, min_thickness);
        
        % 计算超出误差阈值的比例
        error_violations = sum(relative_errors > thickness_uniformity_error) / length(relative_errors);
        thickness_error = max(relative_errors); % 最大误差
        
        % 厚度均匀性奖励/惩罚（简化版）
        if error_violations == 0 && thickness_error <= thickness_uniformity_error
            thickness_bonus = 0.1 * (1 - thickness_error / thickness_uniformity_error);
        else
            thickness_penalty = 0.2 * error_violations + 0.1 * max(0, thickness_error - thickness_uniformity_error);
            thickness_bonus = -thickness_penalty;
        end
    else
        thickness_error = 1.0; % 最大误差
        thickness_bonus = -0.2; % 无覆盖惩罚
    end
    
    % 最终适应度
    fitness = base_fitness + thickness_bonus;
    fitness = max(0, fitness); % 确保适应度不为负
end

%% 稳定的适应度核心计算函数（固定权重，提高稳定性）
function [fitness, coverage, non_uniformity, boundary_points_ratio] = calculateStableFitnessCore(...
    individual, stlModel, alpha, beta, R, ...
    min_thickness, max_thickness, ...
    coverage_weight, uniformity_weight, boundary_penalty_factor, min_boundary_distance, bounds, effective_z_min)
    
    [thickness, invalid_count, valid_points, ~, boundary_points, total_valid_points] = ...
        computeThicknessMetrics(individual, stlModel, alpha, beta, R, ...
        min_thickness, max_thickness, min_boundary_distance, bounds);
    
    % 获取有效区域的顶点索引（Z >= effective_z_min）
    vertices = stlModel.vertices;
    valid_z_indices = vertices(:, 3) >= effective_z_min;
    
    % 只对有效区域的顶点计算覆盖率和均匀性
    thickness_valid_z = thickness(valid_z_indices);
    num_valid_z_vertices = sum(valid_z_indices);
    
    if total_valid_points > 0
        boundary_points_ratio = boundary_points / total_valid_points;
    else
        boundary_points_ratio = 0;
    end
    
    % 计算有效区域的有效覆盖率
    effective_coverage = (thickness_valid_z >= min_thickness) & (thickness_valid_z <= max_thickness);
    coverage = sum(effective_coverage) / max(1, num_valid_z_vertices);
    
    % 使用固定权重（取消动态调整）
    fixed_coverage_weight = coverage_weight;
    fixed_uniformity_weight = uniformity_weight;
    
    % 计算有效区域的均匀性（包含无覆盖区域）
    if num_valid_z_vertices > 0
        mean_thickness_all = mean(thickness_valid_z);
        std_thickness_all = std(thickness_valid_z);
        
        if mean_thickness_all > 0
            cv_all = std_thickness_all / mean_thickness_all;
            non_uniformity = cv_all;
            uniformity_score = 1 / (1 + cv_all);
        else
            non_uniformity = 1;
            uniformity_score = 0;
        end
    else
        non_uniformity = 1;
        uniformity_score = 0;
    end
    
    % 简化的惩罚计算
    invalid_penalty = 0.05 * invalid_count / max(1, length(individual.x));
    
    % 简化的覆盖率惩罚
    coverage_penalty = 0;
    if coverage < 0.3
        coverage_penalty = 0.3 * (0.3 - coverage);
    end
    
    % 简化的边界惩罚
    boundary_penalty = 0;
    boundary_threshold = 0.25;
    if boundary_points_ratio > boundary_threshold
        boundary_penalty = boundary_penalty_factor * (boundary_points_ratio - boundary_threshold);
    end
    
    % 简化的覆盖率奖励机制
    coverage_bonus = 0;
    if coverage > 0.85
        coverage_bonus = 0.2 * (coverage - 0.85) * 4; % 线性奖励
    end
    
    % 计算最终适应度（使用固定权重）
    fitness = fixed_coverage_weight * coverage + ...
              fixed_uniformity_weight * uniformity_score + ...
              coverage_bonus - invalid_penalty - coverage_penalty - boundary_penalty;
    
    % 确保适应度不为负
    fitness = max(0, fitness);
end

%% 简化的重叠区域平滑度计算
function smoothness = calculateSimpleOverlapSmoothness(individual, layer_model, alpha, beta, R)
    if ~isfield(layer_model, 'overlap_bottom_thickness') || isempty(layer_model.overlap_bottom_thickness)
        smoothness = 1.0;
        return;
    end
    
    try
        % 计算当前个体在重叠区域的厚度
        bottom_overlap_info = layer_model.bottom_overlap_info;
        overlap_z_min = bottom_overlap_info.z_min;
        overlap_z_max = bottom_overlap_info.z_max;
        
        % 找到重叠区域的顶点
        layer_vertices = layer_model.layer_vertices;
        layer_normals = layer_model.layer_vertex_normals;
        overlap_vertices_idx = find(layer_vertices(:,3) >= overlap_z_min & layer_vertices(:,3) <= overlap_z_max);
        
        if isempty(overlap_vertices_idx)
            smoothness = 1.0;
            return;
        end
        
        overlap_vertices = layer_vertices(overlap_vertices_idx, :);
        overlap_normals = layer_normals(overlap_vertices_idx, :);
        
        % 计算当前厚度
        current_thickness = computeThicknessForVertices(individual, overlap_vertices, overlap_normals, alpha, beta, R);
        
        % 获取下层厚度
        previous_thickness = layer_model.overlap_bottom_thickness;
        
        if length(current_thickness) ~= length(previous_thickness)
            smoothness = 0.8; % 长度不匹配时的默认值
            return;
        end
        
        % 计算厚度差异的平滑度（简化版）
        thickness_diff = abs(current_thickness - previous_thickness);
        avg_thickness = (current_thickness + previous_thickness) / 2;
        avg_thickness(avg_thickness < 1) = 1; % 避免除零
        
        relative_diff = thickness_diff ./ avg_thickness;
        smoothness = exp(-mean(relative_diff) * 2); % 平滑度评分
    catch
        smoothness = 0.5; % 出错时的默认值
    end
end

%% ==================== 改进的遗传算法操作符（增强稳定性） ====================

%% 稳定的选择操作（改进多样性保持）
function new_pop = stableSelection(pop, fitness, numModels)
    pop_size = length(pop);
    new_pop = pop;
    
    % 改进的多样性保持选择
    % 使用锦标赛选择，但结合适应度排名和多样性考虑
    [~, sorted_indices] = sort(fitness, 'descend');
    
    % 保留前40%的优秀个体，其余使用多样性锦标赛选择
    elite_count = floor(pop_size * 0.4);
    
    for i = 1:pop_size
        if i <= elite_count
            % 直接选择优秀个体
            new_pop(i) = pop(sorted_indices(i));
        else
            % 多样性锦标赛选择
            tournament_size = min(5, pop_size);
            candidates = randperm(pop_size, tournament_size);
            
            % 在候选中选择适应度较好且多样性较高的个体
            candidate_fitness = fitness(candidates);
            [~, best_in_tournament] = max(candidate_fitness);
            new_pop(i) = pop(candidates(best_in_tournament));
        end
    end
end

%% 稳定的交叉操作（减少破坏性）
function new_pop = stableCrossover(pop, fitness, rate, generation, max_generations)
    pop_size = length(pop);
    new_pop = pop;
    
    % 简化的自适应交叉，减少参数变化
    progress = generation / max_generations;
    
    % 使用较稳定的分布指数
    base_eta = 20;
    max_eta = 30;
    eta = base_eta + (max_eta - base_eta) * progress * 0.5; % 减少变化幅度
    
    % 计算适应度排名
    [~, fitness_rank] = sort(fitness, 'descend');
    rank_map = zeros(pop_size, 1);
    for i = 1:pop_size
        rank_map(fitness_rank(i)) = i;
    end
    
    % 改进的交叉策略（更保守）
    for i = 1:2:pop_size-1
        if rand() < rate
            parent1_idx = i;
            parent2_idx = min(i + 1, pop_size);
            parent1 = pop(parent1_idx);
            parent2 = pop(parent2_idx);
            
            % 获取父代适应度排名
            rank1 = rank_map(parent1_idx);
            rank2 = rank_map(parent2_idx);
            
            % 更保守的交叉策略选择
            if rank1 <= pop_size * 0.5 || rank2 <= pop_size * 0.5
                % 高质量个体使用保守交叉
                [child1, child2] = stableConservativeCrossover(parent1, parent2, eta);
            else
                % 普通个体使用标准SBX交叉
                [child1, child2] = stableStandardCrossover(parent1, parent2, eta);
            end
            
            new_pop(i) = child1;
            new_pop(min(i+1, pop_size)) = child2;
        end
    end
end

%% 稳定的保守交叉（更保守）
function [child1, child2] = stableConservativeCrossover(parent1, parent2, eta)
    % 使用更小的扰动，保持优秀基因
    alpha = 0.15; % 更保守的系数
    
    % 生成交叉因子
    u = rand(1, length(parent1.x));
    beta_val = zeros(size(u));
    beta_val(u <= 0.5) = (2*u(u <= 0.5)).^(1/(eta+1));
    beta_val(u > 0.5) = (1./(2*(1-u(u > 0.5)))).^(1/(eta+1));
    
    % 应用保守因子
    beta_val = beta_val * alpha;
    
    % 坐标交叉
    child1_x = 0.5 * ((1+beta_val).*parent1.x + (1-beta_val).*parent2.x);
    child2_x = 0.5 * ((1-beta_val).*parent1.x + (1+beta_val).*parent2.x);
    
    child1_y = 0.5 * ((1+beta_val).*parent1.y + (1-beta_val).*parent2.y);
    child2_y = 0.5 * ((1-beta_val).*parent1.y + (1+beta_val).*parent2.y);
    
    child1_z = 0.5 * ((1+beta_val).*parent1.z + (1-beta_val).*parent2.z);
    child2_z = 0.5 * ((1-beta_val).*parent1.z + (1+beta_val).*parent2.z);
    
    % 方向继承（更稳定）
    child1_direction = parent1.direction;
    child2_direction = parent2.direction;
    
    child1 = struct('x', child1_x, 'y', child1_y, 'z', child1_z, 'direction', child1_direction);
    child2 = struct('x', child2_x, 'y', child2_y, 'z', child2_z, 'direction', child2_direction);
end

%% 稳定的标准交叉
function [child1, child2] = stableStandardCrossover(parent1, parent2, eta)
    u = rand(1, length(parent1.x));
    beta_val = zeros(size(u));
    beta_val(u <= 0.5) = (2*u(u <= 0.5)).^(1/(eta+1));
    beta_val(u > 0.5) = (1./(2*(1-u(u > 0.5)))).^(1/(eta+1));
    
    % 坐标交叉
    child1_x = 0.5 * ((1+beta_val).*parent1.x + (1-beta_val).*parent2.x);
    child2_x = 0.5 * ((1-beta_val).*parent1.x + (1+beta_val).*parent2.x);
    
    child1_y = 0.5 * ((1+beta_val).*parent1.y + (1-beta_val).*parent2.y);
    child2_y = 0.5 * ((1-beta_val).*parent1.y + (1+beta_val).*parent2.y);
    
    child1_z = 0.5 * ((1+beta_val).*parent1.z + (1-beta_val).*parent2.z);
    child2_z = 0.5 * ((1-beta_val).*parent1.z + (1+beta_val).*parent2.z);
    
    % 方向交叉（简化）
    child1_direction = parent1.direction;
    child2_direction = parent2.direction;
    
    child1 = struct('x', child1_x, 'y', child1_y, 'z', child1_z, 'direction', child1_direction);
    child2 = struct('x', child2_x, 'y', child2_y, 'z', child2_z, 'direction', child2_direction);
end

%% 稳定的变异操作（改进自适应性）
function new_pop = stableMutation(pop, fitness, base_rate, generation, max_generations, ...
    sigma_x, sigma_y, x_range, y_range, z_range, bounds, min_boundary_distance, stlModel)
    
    new_pop = pop;
    pop_size = length(pop);
    vertices = stlModel.vertices;
    vertex_normals = stlModel.vertex_normals;
    
    % 获取有效计算区域的参数
    if isfield(stlModel, 'effective_z_min')
        effective_z_min = stlModel.effective_z_min;
    elseif isfield(stlModel, 'model_z_min') && isfield(stlModel, 'base_offset')
        effective_z_min = stlModel.model_z_min + stlModel.base_offset;
    else
        model_z_min = min(vertices(:, 3));
        effective_z_min = model_z_min + 0.1;
    end
    
    % 改进的动态变异率调整（更平滑）
    progress = generation / max_generations;
    adaptive_rate = base_rate * (1 - 0.2 * progress); % 减少变异率衰减幅度
    
    % 计算适应度排名
    [~, fitness_rank] = sort(fitness, 'descend');
    rank_map = zeros(pop_size, 1);
    for i = 1:pop_size
        rank_map(fitness_rank(i)) = i;
    end
    
    for i = 1:pop_size
        individual = pop(i);
        rank = rank_map(i);
        
        % 改进的基于排名的变异率调整（更平滑）
        if rank <= pop_size * 0.3
            mutation_rate = adaptive_rate * 0.6; % 顶部30% - 低变异率
        elseif rank <= pop_size * 0.6
            mutation_rate = adaptive_rate * 0.9; % 中间30% - 中等变异率
        else
            mutation_rate = adaptive_rate * 1.1; % 底部40% - 高变异率
        end
        
        % 改进的变异策略（更稳定的高斯变异）
        mutated_individual = individual;
        
        for j = 1:length(individual.x)
            if rand() < mutation_rate
                mutated_individual = stableGaussianMutation(mutated_individual, j, ...
                    sigma_x, sigma_y, x_range, y_range, z_range, vertices, vertex_normals, effective_z_min);
            end
        end
        
        new_pop(i) = mutated_individual;
    end
end

%% 稳定的高斯变异（减少破坏性）
function mutated_individual = stableGaussianMutation(individual, gene_idx, ...
    sigma_x, sigma_y, x_range, y_range, z_range, vertices, vertex_normals, effective_z_min)
    
    mutated_individual = individual;
    
    % 应用更温和的高斯变异
    x_mutated = individual.x(gene_idx) + sigma_x * 0.3 * randn(); % 进一步减少变异强度
    y_mutated = individual.y(gene_idx) + sigma_y * 0.3 * randn();
    z_mutated = individual.z(gene_idx) + sigma_y * 0.3 * randn();
    
    % 边界处理
    x_mutated = max(x_range(1), min(x_range(2), x_mutated));
    y_mutated = max(y_range(1), min(y_range(2), y_mutated));
    z_mutated = max(max(z_range(1), effective_z_min), min(z_range(2), z_mutated));
    
    % 更新坐标
    mutated_individual.x(gene_idx) = x_mutated;
    mutated_individual.y(gene_idx) = y_mutated;
    mutated_individual.z(gene_idx) = z_mutated;
    
    % 更新方向（简化版）
    try
        new_pos = [x_mutated, y_mutated, z_mutated];
        distances = sqrt(sum((vertices - new_pos).^2, 2));
        [~, nearest_vertex_idx] = min(distances);
        vertex_normal = vertex_normals(nearest_vertex_idx, :);
        
        % 确保法向量有效
        if norm(vertex_normal) > 0
            mutated_individual.direction(gene_idx, :) = -vertex_normal / norm(vertex_normal);
        end
    catch
        % 如果更新方向失败，保持原方向
    end
end

%% ==================== 初始化、可视化和辅助函数 ====================

%% 扩展个体添加新沉积模型点函数（改进稳定性）
function expanded_individual = expandIndividualWithModels(base_individual, additional_models, ...
    stlModel, x_range, y_range, z_range)
    
    % 获取模型数据
    if isfield(stlModel, 'layer_vertices') && isfield(stlModel, 'layer_vertex_normals')
        vertices = stlModel.layer_vertices;
        vertex_normals = stlModel.layer_vertex_normals;
    else
        vertices = stlModel.vertices;
        vertex_normals = stlModel.vertex_normals;
    end
    
    % 获取有效计算区域的参数
    if isfield(stlModel, 'effective_z_min')
        effective_z_min = stlModel.effective_z_min;
    elseif isfield(stlModel, 'model_z_min') && isfield(stlModel, 'base_offset')
        effective_z_min = stlModel.model_z_min + stlModel.base_offset;
    else
        model_z_min = min(vertices(:, 3));
        effective_z_min = model_z_min + 0.1;
    end
    
    % 复制原始个体
    expanded_individual = base_individual;
    
    % 初始化新添加的坐标和方向
    new_x = zeros(1, additional_models);
    new_y = zeros(1, additional_models);
    new_z = zeros(1, additional_models);
    new_directions = zeros(additional_models, 3);
    
    % 计算现有沉积模型在模型表面的覆盖情况
    [coverage_map, ~] = calculateCoverageMap(base_individual, stlModel, vertices, vertex_normals);
    
    % 找到覆盖不足的区域（优先考虑有效区域）
    valid_z_indices = vertices(:, 3) >= effective_z_min;
    uncovered_valid_z = find(valid_z_indices & coverage_map == 0);
    
    % 改进的模型放置策略
    if ~isempty(uncovered_valid_z) && length(uncovered_valid_z) >= additional_models
        % 从未覆盖区域中智能选择
        selected_indices = uncovered_valid_z(randperm(length(uncovered_valid_z), additional_models));
    else
        % 从有效区域中选择，优先选择覆盖较差的区域
        valid_z_vertices = find(valid_z_indices);
        if length(valid_z_vertices) >= additional_models
            selected_indices = valid_z_vertices(randperm(length(valid_z_vertices), additional_models));
        else
            % 最后的备选方案
            selected_indices = randperm(size(vertices, 1), additional_models);
        end
    end
    
    % 为每个新添加的沉积模型设置位置和方向（更保守的偏移）
    for i = 1:additional_models
        vertex_idx = selected_indices(i);
        selected_vertex = vertices(vertex_idx, :);
        selected_normal = vertex_normals(vertex_idx, :);
        
        % 在顶点附近生成沉积模型位置（减少偏移距离）
        offset_distance = 0.3 + rand() * 0.7; % 0.3-1.0cm的随机偏移（更保守）
        spray_pos = selected_vertex + selected_normal * offset_distance;
        
        % 添加更小的随机扰动
        rand_offset = (rand(1,3) - 0.5) * 0.2; % 减少扰动幅度
        spray_pos = spray_pos + rand_offset;
        
        % 确保在有效范围内
        spray_pos(1) = max(x_range(1), min(x_range(2), spray_pos(1)));
        spray_pos(2) = max(y_range(1), min(y_range(2), spray_pos(2)));
        spray_pos(3) = max(max(z_range(1), effective_z_min), min(z_range(2), spray_pos(3)));
        
        new_x(i) = spray_pos(1);
        new_y(i) = spray_pos(2);
        new_z(i) = spray_pos(3);
        new_directions(i, :) = -selected_normal; % 指向表面
    end
    
    % 合并原始个体和新添加的沉积模型
    expanded_individual.x = [expanded_individual.x, new_x];
    expanded_individual.y = [expanded_individual.y, new_y];
    expanded_individual.z = [expanded_individual.z, new_z];
    expanded_individual.direction = [expanded_individual.direction; new_directions];
end

%% 计算覆盖图
function [coverage_map, thickness_map] = calculateCoverageMap(individual, stlModel, vertices, vertex_normals)
    % 设置默认参数值
    alpha = 100;
    beta = 1.5;
    R = 5;
    min_thickness = 0.001;
    
    % 如果未提供顶点和法向量，尝试从stlModel中获取
    if nargin < 3
        if isfield(stlModel, 'layer_vertices') && isfield(stlModel, 'layer_vertex_normals')
            vertices = stlModel.layer_vertices;
            vertex_normals = stlModel.layer_vertex_normals;
        else
            vertices = stlModel.vertices;
            vertex_normals = stlModel.vertex_normals;
        end
    end
    
    % 计算厚度分布
    thickness_map = computeThicknessForVertices(individual, vertices, vertex_normals, alpha, beta, R);
    
    % 生成覆盖图（1表示已覆盖，0表示未覆盖）
    coverage_map = (thickness_map >= min_thickness);
end

%% 改进的种群初始化函数（增强稳定性）
function population = improvedPopulationInitialization(pop_size, numModels, stlModel, ...
    x_range, y_range, z_range, bounds, min_boundary_distance)
    
    population = struct('x', cell(pop_size, 1), 'y', cell(pop_size, 1), 'z', cell(pop_size, 1), 'direction', cell(pop_size, 1));
    vertices = stlModel.vertices;
    vertex_normals = stlModel.vertex_normals;
    
    % 获取有效计算区域的参数
    if isfield(stlModel, 'effective_z_min')
        effective_z_min = stlModel.effective_z_min;
    elseif isfield(stlModel, 'model_z_min') && isfield(stlModel, 'base_offset')
        effective_z_min = stlModel.model_z_min + stlModel.base_offset;
    else
        model_z_min = min(vertices(:, 3));
        effective_z_min = model_z_min + 0.1;
    end
    
    % 策略1: 基于顶点密度的初始化 (50%的个体)
    strategy1_count = round(pop_size * 0.5);
    
    % 计算顶点密度
    vertex_density = calculateVertexDensity(vertices, bounds);
    
    for i = 1:strategy1_count
        x_coords = zeros(1, numModels);
        y_coords = zeros(1, numModels);
        z_coords = zeros(1, numModels);
        directions = zeros(numModels, 3);
        
        for j = 1:numModels
            selected_vertex_idx = selectVertexByDensity(vertices, vertex_density);
            selected_vertex = vertices(selected_vertex_idx, :);
            selected_normal = vertex_normals(selected_vertex_idx, :);
            
            % 在顶点周围生成喷涂点（减少偏移范围）
            offset_distance = 0.4 + rand() * 0.8; % 减少偏移范围
            spray_pos = selected_vertex + selected_normal * offset_distance;
            
            % 确保在有效范围内
            spray_pos(1) = max(x_range(1), min(x_range(2), spray_pos(1)));
            spray_pos(2) = max(y_range(1), min(y_range(2), spray_pos(2)));
            spray_pos(3) = max(max(z_range(1), effective_z_min), min(z_range(2), spray_pos(3)));
            
            x_coords(j) = spray_pos(1);
            y_coords(j) = spray_pos(2);
            z_coords(j) = spray_pos(3);
            directions(j, :) = -selected_normal;
        end
        
        population(i).x = x_coords;
        population(i).y = y_coords;
        population(i).z = z_coords;
        population(i).direction = directions;
    end
    
    % 策略2: 拉丁超立方采样 (50%的个体)
    strategy2_count = pop_size - strategy1_count;
    
    for i = strategy1_count+1:pop_size
        x_coords = zeros(1, numModels);
        y_coords = zeros(1, numModels);
        z_coords = zeros(1, numModels);
        directions = zeros(numModels, 3);
        
        % 拉丁超立方采样
        x_partitions = linspace(x_range(1), x_range(2), numModels+1);
        y_partitions = linspace(y_range(1), y_range(2), numModels+1);
        z_partitions = linspace(max(z_range(1), effective_z_min), z_range(2), numModels+1);
        
        x_indices = randperm(numModels);
        y_indices = randperm(numModels);
        z_indices = randperm(numModels);
        
        for j = 1:numModels
            x_idx = x_indices(j);
            y_idx = y_indices(j);
            z_idx = z_indices(j);
            
            x_coords(j) = x_partitions(x_idx) + rand() * (x_partitions(x_idx+1) - x_partitions(x_idx));
            y_coords(j) = y_partitions(y_idx) + rand() * (y_partitions(y_idx+1) - y_partitions(y_idx));
            z_coords(j) = max(effective_z_min, z_partitions(z_idx) + rand() * (z_partitions(z_idx+1) - z_partitions(z_idx)));
            
            % 找到最近顶点并设置方向
            spray_pos = [x_coords(j), y_coords(j), z_coords(j)];
            distances = sqrt(sum((vertices - spray_pos).^2, 2));
            [~, nearest_vertex_idx] = min(distances);
            vertex_normal = vertex_normals(nearest_vertex_idx, :);
            directions(j, :) = -vertex_normal;
        end
        
        population(i).x = x_coords;
        population(i).y = y_coords;
        population(i).z = z_coords;
        population(i).direction = directions;
    end
end

%% 单层种群初始化函数（增强稳定性）
function population = improvedPopulationInitializationLayer(pop_size, numModels, layer_model, ...
    x_range, y_range, z_range, bounds, min_boundary_distance)
    
    population = struct('x', cell(pop_size, 1), 'y', cell(pop_size, 1), 'z', cell(pop_size, 1), 'direction', cell(pop_size, 1));
    vertices = layer_model.layer_vertices;
    vertex_normals = layer_model.layer_vertex_normals;
    
    % 获取有效计算区域的参数
    if isfield(layer_model, 'effective_z_min')
        effective_z_min = layer_model.effective_z_min;
    elseif isfield(layer_model, 'model_z_min') && isfield(layer_model, 'base_offset')
        effective_z_min = layer_model.model_z_min + layer_model.base_offset;
    else
        model_z_min = min(vertices(:, 3));
        effective_z_min = model_z_min + 0.1;
    end
    
    % 策略1: 基于顶点密度的初始化 (40%的个体)
    strategy1_count = round(pop_size * 0.4);
    vertex_density = calculateVertexDensity(vertices, bounds);
    
    for i = 1:strategy1_count
        x_coords = zeros(1, numModels);
        y_coords = zeros(1, numModels);
        z_coords = zeros(1, numModels);
        directions = zeros(numModels, 3);
        
        for j = 1:numModels
            selected_vertex_idx = selectVertexByDensity(vertices, vertex_density);
            selected_vertex = vertices(selected_vertex_idx, :);
            selected_normal = vertex_normals(selected_vertex_idx, :);
            
            % 减少偏移距离以增强稳定性
            offset_distance = 0.4 + rand() * 0.8;
            spray_pos = selected_vertex + selected_normal * offset_distance;
            
            spray_pos(1) = max(x_range(1), min(x_range(2), spray_pos(1)));
            spray_pos(2) = max(y_range(1), min(y_range(2), spray_pos(2)));
            spray_pos(3) = max(max(z_range(1), effective_z_min), min(z_range(2), spray_pos(3)));
            
            x_coords(j) = spray_pos(1);
            y_coords(j) = spray_pos(2);
            z_coords(j) = spray_pos(3);
            directions(j, :) = -selected_normal;
        end
        
        population(i).x = x_coords;
        population(i).y = y_coords;
        population(i).z = z_coords;
        population(i).direction = directions;
    end
    
    % 策略2: 拉丁超立方采样 (60%的个体)
    strategy2_count = pop_size - strategy1_count;
    
    for i = strategy1_count+1:pop_size
        x_coords = zeros(1, numModels);
        y_coords = zeros(1, numModels);
        z_coords = zeros(1, numModels);
        directions = zeros(numModels, 3);
        
        x_partitions = linspace(x_range(1), x_range(2), numModels+1);
        y_partitions = linspace(y_range(1), y_range(2), numModels+1);
        z_partitions = linspace(max(z_range(1), effective_z_min), z_range(2), numModels+1);
        
        x_indices = randperm(numModels);
        y_indices = randperm(numModels);
        z_indices = randperm(numModels);
        
        for j = 1:numModels
            x_idx = x_indices(j);
            y_idx = y_indices(j);
            z_idx = z_indices(j);
            
            x_coords(j) = x_partitions(x_idx) + rand() * (x_partitions(x_idx+1) - x_partitions(x_idx));
            y_coords(j) = y_partitions(y_idx) + rand() * (y_partitions(y_idx+1) - y_partitions(y_idx));
            z_coords(j) = max(effective_z_min, z_partitions(z_idx) + rand() * (z_partitions(z_idx+1) - z_partitions(z_idx)));
            
            spray_pos = [x_coords(j), y_coords(j), z_coords(j)];
            distances = sqrt(sum((vertices - spray_pos).^2, 2));
            [~, nearest_vertex_idx] = min(distances);
            vertex_normal = vertex_normals(nearest_vertex_idx, :);
            directions(j, :) = -vertex_normal;
        end
        
        population(i).x = x_coords;
        population(i).y = y_coords;
        population(i).z = z_coords;
        population(i).direction = directions;
    end
end

%% 计算顶点密度的辅助函数
function density = calculateVertexDensity(vertices, bounds)
    grid_size = 20;
    density = zeros(size(vertices, 1), 1);
    
    for i = 1:size(vertices, 1)
        vertex = vertices(i, :);
        radius = 2.0;
        distances = sqrt(sum((vertices - vertex).^2, 2));
        neighbors = sum(distances <= radius);
        density(i) = neighbors / (4/3 * pi * radius^3);
    end
end

%% 根据密度选择顶点的辅助函数
function selected_idx = selectVertexByDensity(vertices, density)
    total_density = sum(density);
    if total_density == 0
        selected_idx = randi(size(vertices, 1));
        return;
    end
    
    probabilities = density / total_density;
    cumulative_prob = cumsum(probabilities);
    
    r = rand();
    selected_idx = find(cumulative_prob >= r, 1);
    if isempty(selected_idx)
        selected_idx = size(vertices, 1);
    end
end

%% 初始化最终优化种群（增强稳定性）
function population = initFinalPopulation(pop_size, numModels, stlModel, ...
    x_range, y_range, z_range, bounds, min_boundary_distance, initial_solution)
    
    if isfield(stlModel, 'effective_z_min')
        effective_z_min = stlModel.effective_z_min;
    elseif isfield(stlModel, 'model_z_min') && isfield(stlModel, 'base_offset')
        effective_z_min = stlModel.model_z_min + stlModel.base_offset;
    else
        model_z_min = min(stlModel.vertices(:, 3));
        effective_z_min = model_z_min + 0.1;
    end
    
    population = struct('x', cell(pop_size, 1), 'y', cell(pop_size, 1), 'z', cell(pop_size, 1), 'direction', cell(pop_size, 1));
    
    initial_numModels = length(initial_solution.x);
    
    % 第一个个体：直接使用初始解
    if initial_numModels > numModels
        select_indices = randperm(initial_numModels, numModels);
        population(1).x = initial_solution.x(select_indices);
        population(1).y = initial_solution.y(select_indices);
        population(1).z = initial_solution.z(select_indices);
        population(1).direction = initial_solution.direction(select_indices, :);
    elseif initial_numModels < numModels
        population(1).x = [initial_solution.x, zeros(1, numModels - initial_numModels)];
        population(1).y = [initial_solution.y, zeros(1, numModels - initial_numModels)];
        population(1).z = [initial_solution.z, zeros(1, numModels - initial_numModels)];
        population(1).direction = [initial_solution.direction; zeros(numModels - initial_numModels, 3)];
        
        vertices = stlModel.vertices;
        vertex_normals = stlModel.vertex_normals;
        
        for j = initial_numModels+1:numModels
            vertex_idx = randi(size(vertices, 1));
            selected_vertex = vertices(vertex_idx, :);
            selected_normal = vertex_normals(vertex_idx, :);
            
            offset_distance = 0.4 + rand() * 0.8; % 减少偏移距离
            spray_pos = selected_vertex + selected_normal * offset_distance;
            
            spray_pos(1) = max(x_range(1), min(x_range(2), spray_pos(1)));
            spray_pos(2) = max(y_range(1), min(y_range(2), spray_pos(2)));
            spray_pos(3) = max(max(z_range(1), effective_z_min), min(z_range(2), spray_pos(3)));
            
            population(1).x(j) = spray_pos(1);
            population(1).y(j) = spray_pos(2);
            population(1).z(j) = spray_pos(3);
            population(1).direction(j, :) = -selected_normal;
        end
    else
        population(1).x = initial_solution.x;
        population(1).y = initial_solution.y;
        population(1).z = initial_solution.z;
        population(1).direction = initial_solution.direction;
    end
    
    % 生成剩余种群，基于第一个个体进行更保守的变异
    for i = 2:pop_size
        population(i).x = population(1).x;
        population(i).y = population(1).y;
        population(i).z = population(1).z;
        population(i).direction = population(1).direction;
        
        for j = 1:numModels
            if rand() < 0.2 % 降低变异概率以增强稳定性
                offset_x = randn() * 0.6; % 减少变异强度
                offset_y = randn() * 0.6;
                offset_z = randn() * 0.3;
                
                new_x = population(i).x(j) + offset_x;
                new_y = population(i).y(j) + offset_y;
                new_z = population(i).z(j) + offset_z;
                
                new_x = max(x_range(1), min(x_range(2), new_x));
                new_y = max(y_range(1), min(y_range(2), new_y));
                new_z = max(max(z_range(1), effective_z_min), min(z_range(2), new_z));
                
                population(i).x(j) = new_x;
                population(i).y(j) = new_y;
                population(i).z(j) = new_z;
                
                spray_pos = [new_x, new_y, new_z];
                distances = sqrt(sum((stlModel.vertices - spray_pos).^2, 2));
                [~, nearest_vertex_idx] = min(distances);
                vertex_normal = stlModel.vertex_normals(nearest_vertex_idx, :);
                population(i).direction(j, :) = -vertex_normal;
            end
        end
    end
end

%% 厚度计算函数
function [thickness, invalid_count, valid_points, invalid_points, boundary_points, total_valid_points] = ...
   computeThicknessMetrics(individual, stlModel, alpha, beta, R, ...
   min_thickness, max_thickness, min_boundary_distance, bounds)
   
   vertices = stlModel.vertices;
   vertex_normals = stlModel.vertex_normals;
   
   thickness = zeros(size(vertices, 1), 1);
   
   spray_positions = [individual.x', individual.y', individual.z'];
   spray_directions = individual.direction;
   
   min_bounds = bounds(1,:);
   max_bounds = bounds(2,:);
   
   boundary_margin = min_boundary_distance;
   boundary_min_x = min_bounds(1) + boundary_margin;
   boundary_max_x = max_bounds(1) - boundary_margin;
   boundary_min_y = min_bounds(2) + boundary_margin;
   boundary_max_y = max_bounds(2) - boundary_margin;
   boundary_min_z = min_bounds(3) + boundary_margin;
   boundary_max_z = max_bounds(3) - boundary_margin;
   
   valid_points = [];
   invalid_points = [];
   invalid_count = 0;
   boundary_points = 0;
   total_valid_points = 0;
   
   for i = 1:size(spray_positions, 1)
       spray_pos = spray_positions(i, :);
       spray_dir = spray_directions(i, :);
       
       if spray_pos(1) < min_bounds(1) || spray_pos(1) > max_bounds(1) || ...
          spray_pos(2) < min_bounds(2) || spray_pos(2) > max_bounds(2) || ...
          spray_pos(3) < min_bounds(3) || spray_pos(3) > max_bounds(3)
           invalid_count = invalid_count + 1;
           invalid_points = [invalid_points; [spray_pos, spray_dir]];
           continue;
       else
           valid_points = [valid_points; [spray_pos, spray_dir]];
           total_valid_points = total_valid_points + 1;
           
           if spray_pos(1) < boundary_min_x || spray_pos(1) > boundary_max_x || ...
              spray_pos(2) < boundary_min_y || spray_pos(2) > boundary_max_y || ...
              spray_pos(3) < boundary_min_z || spray_pos(3) > boundary_max_z
               boundary_points = boundary_points + 1;
           end
       end
       
       distances = sqrt(sum((vertices - spray_pos).^2, 2));
       valid_vertices = find(distances <= R);
       
       for j = 1:length(valid_vertices)
           vertex_idx = valid_vertices(j);
           dist = distances(vertex_idx);
           
           vertex_normal = vertex_normals(vertex_idx, :);
           dot_product = dot(-spray_dir, vertex_normal);
           
           if dot_product > 0
               thickness_val = alpha * (1 - (dist^2 / R^2))^(beta - 1);
               thickness(vertex_idx) = thickness(vertex_idx) + thickness_val;
           end
       end
   end
end

%% 计算给定顶点的厚度
function thickness = computeThicknessForVertices(individual, vertices, vertex_normals, alpha, beta, R)
    thickness = zeros(size(vertices, 1), 1);
    
    spray_positions = [individual.x', individual.y', individual.z'];
    spray_directions = individual.direction;
    
    for i = 1:size(spray_positions, 1)
        spray_pos = spray_positions(i, :);
        spray_dir = spray_directions(i, :);
        
        distances = sqrt(sum((vertices - spray_pos).^2, 2));
        valid_vertices = find(distances <= R);
        
        for j = 1:length(valid_vertices)
            vertex_idx = valid_vertices(j);
            dist = distances(vertex_idx);
            
            vertex_normal = vertex_normals(vertex_idx, :);
            dot_product = dot(-spray_dir, vertex_normal);
            
            if dot_product > 0
                thickness_val = alpha * (1 - (dist^2 / R^2))^(beta - 1);
                thickness(vertex_idx) = thickness(vertex_idx) + thickness_val;
            end
        end
    end
end

%% 计算给定顶点的厚度分布
function thickness_map = computeThicknessDistributionForLayer(individual, layer_model, alpha, beta, R)
    vertices = layer_model.layer_vertices;
    vertex_normals = layer_model.layer_vertex_normals;
    thickness_map = computeThicknessForVertices(individual, vertices, vertex_normals, alpha, beta, R);
end

%% 计算最终分布及详细统计
function [fitness, coverage, non_uniformity, boundary_points_ratio, thickness, invalid_count, valid_points, invalid_points, metrics] = ...
    calculateFinalDistribution(individual, stlModel, alpha, beta, R, ...
    min_thickness, max_thickness, coverage_weight, uniformity_weight, ...
    boundary_penalty_factor, thickness_uniformity_error, min_boundary_distance, bounds)
    
    if isfield(stlModel, 'effective_z_min')
        effective_z_min = stlModel.effective_z_min;
    elseif isfield(stlModel, 'model_z_min') && isfield(stlModel, 'base_offset')
        effective_z_min = stlModel.model_z_min + stlModel.base_offset;
    else
        model_z_min = min(stlModel.vertices(:, 3));
        effective_z_min = model_z_min + 0.1;
    end
    
    [thickness, invalid_count, valid_points, invalid_points, boundary_points, total_valid_points] = ...
        computeThicknessMetrics(individual, stlModel, alpha, beta, R, ...
        min_thickness, max_thickness, min_boundary_distance, bounds);
    
    vertices = stlModel.vertices;
    valid_z_indices = vertices(:, 3) >= effective_z_min;
    
    thickness_valid_z = thickness(valid_z_indices);
    vertices_valid_z = vertices(valid_z_indices, :);
    num_valid_z_vertices = sum(valid_z_indices);
    
    if total_valid_points > 0
        boundary_points_ratio = boundary_points / total_valid_points;
    else
        boundary_points_ratio = 0;
    end
    
    effective_coverage = (thickness_valid_z >= min_thickness) & (thickness_valid_z <= max_thickness);
    coverage = sum(effective_coverage) / num_valid_z_vertices;
    
    if num_valid_z_vertices > 0
        mean_thickness_all = mean(thickness_valid_z);
        std_thickness_all = std(thickness_valid_z);
        
        if mean_thickness_all > 0
            cv_all = std_thickness_all / mean_thickness_all;
            non_uniformity = cv_all;
        else
            non_uniformity = 1;
        end
        
        metrics.mean_thickness_all = mean_thickness_all;
        metrics.std_thickness_all = std_thickness_all;
        metrics.cv_all = cv_all;
    else
        non_uniformity = 1;
        metrics.mean_thickness_all = 0;
        metrics.std_thickness_all = 0;
        metrics.cv_all = 0;
    end
    
    covered_thickness = thickness_valid_z(effective_coverage);
    if ~isempty(covered_thickness)
        metrics.mean_thickness = mean(covered_thickness);
        metrics.std_thickness = std(covered_thickness);
        metrics.min_thickness = min(covered_thickness);
        metrics.max_thickness = max(covered_thickness);
        metrics.percentile_25 = prctile(covered_thickness, 25);
        metrics.percentile_50 = prctile(covered_thickness, 50);
        metrics.percentile_75 = prctile(covered_thickness, 75);
        
        relative_errors = abs(covered_thickness - metrics.mean_thickness) / metrics.mean_thickness;
        metrics.max_thickness_error = max(relative_errors);
        metrics.thickness_uniformity_ratio = sum(relative_errors <= thickness_uniformity_error) / length(relative_errors);
    else
        metrics.mean_thickness = 0;
        metrics.std_thickness = 0;
        metrics.min_thickness = 0;
        metrics.max_thickness = 0;
        metrics.percentile_25 = 0;
        metrics.percentile_50 = 0;
        metrics.percentile_75 = 0;
        metrics.max_thickness_error = 1.0;
        metrics.thickness_uniformity_ratio = 0;
    end
   
    vertex_normals_valid_z = stlModel.vertex_normals(valid_z_indices, :);
    
    thickness_centers = zeros(size(valid_points, 1), 3);
    center_projection_status = zeros(size(valid_points, 1), 1);
    
    for i = 1:size(valid_points, 1)
        spray_pos = valid_points(i, 1:3);
        spray_dir = valid_points(i, 4:6);
        
        local_thickness = zeros(num_valid_z_vertices, 1);
        distances = sqrt(sum((vertices_valid_z - spray_pos).^2, 2));
        valid_vertices = find(distances <= R);
        
        for j = 1:length(valid_vertices)
            vertex_idx = valid_vertices(j);
            dist = distances(vertex_idx);
            vertex_normal = vertex_normals_valid_z(vertex_idx, :);
            
            spray_dir_vec = spray_dir(:)';
            vertex_normal_vec = vertex_normal(:)';
            
            dot_product = dot(-spray_dir_vec, vertex_normal_vec);
            
            if dot_product > 0
                local_thickness(vertex_idx) = alpha * (1 - (dist^2 / R^2))^(beta - 1);
            end
        end
        
        [max_local_thickness, max_idx] = max(local_thickness);
        
        if max_local_thickness > 0
            thickness_centers(i, :) = vertices_valid_z(max_idx, :);
            center_projection_status(i) = 1;
        else
            [~, nearest_idx] = min(distances);
           if nearest_idx <= size(vertices_valid_z, 1)
                thickness_centers(i, :) = vertices_valid_z(nearest_idx, :);
            else
                thickness_centers(i, :) = vertices_valid_z(1, :);
            end
            center_projection_status(i) = 0;
        end
    end
    
    metrics.thickness_centers = thickness_centers;
    metrics.center_projection_status = center_projection_status;
    metrics.effective_z_min = effective_z_min;
    
    metrics.simple_coverage_ratio = coverage;
    metrics.effective_coverage_ratio = coverage;
    metrics.over_coverage_ratio = sum(thickness_valid_z > max_thickness) / num_valid_z_vertices;
    metrics.under_coverage_ratio = sum(thickness_valid_z < min_thickness & thickness_valid_z > 0) / num_valid_z_vertices;
    metrics.zero_coverage_ratio = sum(thickness_valid_z == 0) / num_valid_z_vertices;
    metrics.boundary_points_ratio = boundary_points_ratio;
    
    invalid_penalty = 0.05 * invalid_count;
    
    coverage_penalty = 0;
    if coverage < 0.5
        coverage_penalty = 0.2 * (0.5 - coverage);
    end
    
    boundary_penalty = 0;
    boundary_threshold = 0.3;
    if boundary_points_ratio > boundary_threshold
        boundary_penalty = boundary_penalty_factor * (boundary_points_ratio - boundary_threshold);
    end
    
    uniformity_penalty = 0;
    if non_uniformity > 0.3
        uniformity_penalty = 0.2 * (non_uniformity - 0.3);
    end
    
    thickness_penalty = 0;
    if isfield(metrics, 'thickness_uniformity_ratio') && metrics.thickness_uniformity_ratio < 1.0
        thickness_penalty = 0.3 * (1.0 - metrics.thickness_uniformity_ratio);
    end
    
    fitness = coverage_weight * coverage + uniformity_weight * (1 - non_uniformity) - ...
              invalid_penalty - coverage_penalty - boundary_penalty - uniformity_penalty - thickness_penalty;
end

%% 修改后的表面积计算函数（向量化方式）
function area = estimate_surface_area(vertices, faces)
    v1 = vertices(faces(:, 1), :);
    v2 = vertices(faces(:, 2), :);
    v3 = vertices(faces(:, 3), :);
    
    edge1 = v2 - v1;
    edge2 = v3 - v1;
    
    cross_products = cross(edge1, edge2);
    
    triangle_areas = 0.5 * sqrt(sum(cross_products.^2, 2));
    area = sum(triangle_areas);
end

%% 新的简化几何复杂度计算函数
function complexity = calculate_simplified_complexity(stlModel)
    normals = stlModel.vertex_normals;
    
    if size(normals, 1) > 1000
        sample_indices = randperm(size(normals, 1), 1000);
        sample_normals = normals(sample_indices, :);
    else
        sample_normals = normals;
    end
    
    variance_xyz = var(sample_normals);
    total_variance = sum(variance_xyz);
    
    curvature_factor = 1.0 + min(0.5, total_variance * 3);
    
    complexity = min(1.6, max(1.0, curvature_factor));
end

%% 修改后的最优模型数量计算函数
function model_count = calculate_optimal_model_count(stlModel, bounds, alpha, beta, R, min_thickness, max_thickness, user_complexity_factor)
    vertices = stlModel.vertices;
    faces = stlModel.faces;
    
    vertex_count = size(vertices, 1);
    face_count = size(faces, 1);
    surface_area = estimate_surface_area(vertices, faces);
    model_volume = prod(bounds(2,:) - bounds(1,:));
    vertex_density = vertex_count / model_volume;
    
    if vertex_density > 10
        overlap_factor = 0.25;
    else
        overlap_factor = 0.3;
    end
    
    avg_face_area = surface_area / face_count;
    radius_factor = min(0.9, max(0.8, 0.85 + log10(avg_face_area + 0.01) * 0.05));
    
    single_model_coverage_area = pi * (R * radius_factor)^2;
    effective_coverage_per_model = single_model_coverage_area * (1 - overlap_factor);
    
    theoretical_count = ceil(surface_area / effective_coverage_per_model);
    
    complexity_factor = calculate_simplified_complexity(stlModel);
    
    if nargin >= 8 && ~isempty(user_complexity_factor)
        complexity_factor = complexity_factor * user_complexity_factor;
    end
    
    model_count = round(theoretical_count * complexity_factor);
    
    [usable_memory, cpu_cores] = get_system_resources();
    resource_limit = min(cpu_cores * 150, usable_memory * 0.6 / 1);
    
    if model_count > resource_limit
        warning('计算的沉积模型数量(%d)可能超出当前计算资源能力(%d)，自动调整。', model_count, resource_limit);
        model_count = resource_limit;
    end
    
    fprintf('模型分析: 顶点数=%d, 面片数=%d, 表面积=%.2f\n', vertex_count, face_count, surface_area);
    fprintf('自适应参数: 重叠因子=%.2f, 有效半径=%.2f, 复杂度因子=%.2f\n', overlap_factor, radius_factor, complexity_factor);
    fprintf('根据模型分析，初始沉积模型数量设置为: %d\n', model_count);
end

%% 获取系统资源的辅助函数
function [memory_mb, cpu_cores] = get_system_resources()
    try
        [~, meminfo] = system('cat /proc/meminfo | grep MemAvailable');
        memory_available = str2double(regexp(meminfo, '\d+', 'match'));
        memory_mb = memory_available / 1024;
    catch
        try
            mem_info = memory;
            memory_mb = mem_info.MemAvailableAllArrays / 1048576;
        catch
            memory_mb = 4000; % 默认4GB
        end
    end
    
    try
        cpu_cores = feature('numcores');
    catch
        cpu_cores = 4;
    end
end

%% 改进的可视化函数
function visualizeResults(individual, stlModel, thickness_distribution, metrics, ...
   alpha, beta, R, min_thickness, max_thickness, thickness_uniformity_error, target_coverage)
   
   vertices = stlModel.vertices;
   faces = stlModel.faces;
   
   if isfield(stlModel, 'effective_z_min')
       effective_z_min = stlModel.effective_z_min;
   elseif isfield(stlModel, 'model_z_min') && isfield(stlModel, 'base_offset')
       effective_z_min = stlModel.model_z_min + stlModel.base_offset;
   else
       model_z_min = min(vertices(:, 3));
       effective_z_min = model_z_min + 0.1;
   end
   
   valid_z_indices = vertices(:, 3) >= effective_z_min;
   thickness_valid_z = thickness_distribution(valid_z_indices);
   
   % 3D厚度分布可视化
   figure('Name', sprintf('3D厚度分布 (有效区域 Z≥%.3f)', effective_z_min), 'Position', [100, 100, 700, 600]);
   
   colormap_scheme = 'jet';
   
   effective_coverage = (thickness_valid_z >= min_thickness) & ...
                        (thickness_valid_z <= max_thickness);
   
   if any(effective_coverage)
       effective_thickness = thickness_valid_z(effective_coverage);
       thickness_min = min(effective_thickness);
       thickness_max = max(effective_thickness);
       
       if thickness_max > thickness_min
           color_range = [thickness_min, thickness_max];
       else
           color_range = [thickness_min, thickness_min + 1];
       end
   else
       color_range = [min_thickness, min_thickness + 1];
       thickness_min = min_thickness;
       thickness_max = min_thickness + 1;
   end
   
   color_data = thickness_distribution;
   color_data(~valid_z_indices) = NaN;
   color_data(valid_z_indices & thickness_distribution == 0) = thickness_min;
   
   thickness_model = patch('Vertices', vertices, 'Faces', faces, ...
         'FaceVertexCData', color_data, 'FaceColor', 'interp', ...
         'EdgeColor', 'k', 'EdgeAlpha', 0.1);
   
   colormap(colormap_scheme);
   c = colorbar;
   ylabel(c, '厚度 (μm)', 'FontSize', 12);
   
   caxis(color_range);
   
   if any(thickness_valid_z > 0)
       avg_thickness_display = mean(thickness_valid_z(thickness_valid_z > 0));
   else
       avg_thickness_display = 0;
   end
   
   title(['喷涂厚度分布 (有效区域 Z≥', sprintf('%.3f', effective_z_min), ', 平均厚度: ', num2str(avg_thickness_display, '%.2f'), ' μm)'], 'FontSize', 14);
   xlabel('X /cm', 'FontSize', 12);
   ylabel('Y /cm', 'FontSize', 12);
   zlabel('Z /cm', 'FontSize', 12);
   axis equal;
   view(3);
   light('Position',[1 1 1],'Style','infinite');
   lighting gouraud;
   grid on;
   
   hold on;
   if isfield(metrics, 'thickness_centers') && ~isempty(metrics.thickness_centers)
       scatter3(metrics.thickness_centers(:, 1), metrics.thickness_centers(:, 2), metrics.thickness_centers(:, 3), ...
           20, 'r', 'filled', 'Marker', 'o', 'LineWidth', 2, 'MarkerEdgeColor', 'k');
   end
   
   bounds = [min(vertices); max(vertices)];
   x_line = [bounds(1,1), bounds(2,1), bounds(2,1), bounds(1,1), bounds(1,1)];
   y_line = [bounds(1,2), bounds(1,2), bounds(2,2), bounds(2,2), bounds(1,2)];
   z_line = repmat(effective_z_min, 1, 5);
   plot3(x_line, y_line, z_line, 'r-', 'LineWidth', 2);
   hold off;
   
   % 简化的其他可视化图表
   num_valid_z_vertices = sum(valid_z_indices);
   coverage_ratio_z = sum(effective_coverage) / num_valid_z_vertices * 100;
   uniformity_info = '';
   if isfield(metrics, 'thickness_uniformity_ratio')
       uniformity_info = sprintf(', 厚度均匀性达标率: %.1f%%', metrics.thickness_uniformity_ratio*100);
   end
   text(0.02, 0.98, sprintf('有效区域覆盖: %.1f%%%s', coverage_ratio_z, uniformity_info), ...
       'Units', 'normalized', 'FontSize', 10, 'BackgroundColor', 'white', 'EdgeColor', 'black');
   
   % 覆盖率类型分布
   figure('Name', sprintf('覆盖率类型分布 (有效区域 Z≥%.3f)', effective_z_min), 'Position', [100, 700, 600, 400]);
   
   effective_coverage_z = (thickness_valid_z >= min_thickness) & (thickness_valid_z <= max_thickness);
   over_coverage_z = thickness_valid_z > max_thickness;
   under_coverage_z = thickness_valid_z < min_thickness & thickness_valid_z > 0;
   zero_coverage_z = thickness_valid_z == 0;
   
   coverage_labels = {'有效覆盖', '过度覆盖', '覆盖不足', '无覆盖'};
   coverage_values = [
       sum(effective_coverage_z), 
       sum(over_coverage_z), 
       sum(under_coverage_z), 
       sum(zero_coverage_z)
   ];
   coverage_percentages = coverage_values / num_valid_z_vertices * 100;
   
   pie_colors = [0.2 0.8 0.2;
                 1.0 0.6 0.0;
                 1.0 1.0 0.0;
                 0.8 0.8 0.8];
   
   pie_handle = pie(coverage_values, [0 0 0 0]);
   
   for i = 1:2:length(pie_handle)
       color_idx = (i+1)/2;
       if color_idx <= size(pie_colors, 1)
           set(pie_handle(i), 'FaceColor', pie_colors(color_idx, :));
       end
   end
   
   title(sprintf('覆盖率类型分布 (有效区域 Z≥%.3f)', effective_z_min), 'FontSize', 14);
   legend(sprintf('有效覆盖: %.2f%%', coverage_percentages(1)), ...
          sprintf('过度覆盖: %.2f%%', coverage_percentages(2)), ...
          sprintf('覆盖不足: %.2f%%', coverage_percentages(3)), ...
          sprintf('无覆盖: %.2f%%', coverage_percentages(4)), ...
          'Location', 'southoutside', 'Orientation', 'horizontal');
   
   % 新增：算法收敛性报告图
   figure('Name', '优化算法稳定性报告', 'Position', [800, 100, 600, 400]);
   
   % 显示最终的稳定性指标
   subplot(2, 2, 1);
   stability_scores = [
       metrics.simple_coverage_ratio * 100,
       (1 - metrics.cv_all) * 100,
       metrics.thickness_uniformity_ratio * 100,
       (1 - metrics.boundary_points_ratio) * 100
   ];
   stability_labels = {'覆盖率', '均匀性', '厚度一致性', '边界稳定性'};
   
   bar(stability_scores, 'FaceColor', [0.3 0.6 0.9]);
   set(gca, 'XTickLabel', stability_labels);
   ylabel('稳定性分数 (%)');
   title('算法稳定性指标');
   ylim([0 105]);
   grid on;
   
   for i = 1:length(stability_scores)
       text(i, stability_scores(i) + 2, sprintf('%.1f%%', stability_scores(i)), ...
           'HorizontalAlignment', 'center', 'FontWeight', 'bold');
   end
   
   % 显示收敛状态
   subplot(2, 2, 2);
% 判断收敛状态
   if metrics.simple_coverage_ratio >= target_coverage*0.95
       convergence_status = '已收敛';
   else
       convergence_status = '部分收敛';
   end
   
   % 判断稳定性
   if mean(stability_scores) >= 80
       stability_status = '优秀';
   elseif mean(stability_scores) >= 60
       stability_status = '良好';
   else
       stability_status = '一般';
   end
   
   convergence_info = {
       sprintf('目标覆盖率: %.1f%%', target_coverage*100),
       sprintf('实际覆盖率: %.1f%%', metrics.simple_coverage_ratio*100),
       sprintf('收敛状态: %s', convergence_status),
       sprintf('稳定性: %s', stability_status)
   };
   
   text(0.1, 0.8, convergence_info{1}, 'Units', 'normalized', 'FontSize', 11);
   text(0.1, 0.6, convergence_info{2}, 'Units', 'normalized', 'FontSize', 11);
   text(0.1, 0.4, convergence_info{3}, 'Units', 'normalized', 'FontSize', 11, 'FontWeight', 'bold');
   text(0.1, 0.2, convergence_info{4}, 'Units', 'normalized', 'FontSize', 11, 'FontWeight', 'bold');
   
   set(gca, 'XTick', [], 'YTick', []);
   title('收敛状态报告');
   box on;
   
   % 显示厚度分布统计
   subplot(2, 2, 3);
   if ~isempty(thickness_valid_z(thickness_valid_z > 0))
       hist(thickness_valid_z(thickness_valid_z > 0), 20);
       xlabel('厚度 (μm)');
       ylabel('频数');
       title('厚度分布直方图');
       grid on;
   else
       text(0.5, 0.5, '无有效厚度数据', 'Units', 'normalized', 'HorizontalAlignment', 'center');
       title('厚度分布直方图');
   end
   
   % 显示优化总结
   subplot(2, 2, 4);
   summary_info = {
       sprintf('沉积模型数: %d', length(individual.x)),
       sprintf('有效模型数: %d', size(metrics.thickness_centers, 1)),
       sprintf('模型利用率: %.1f%%', size(metrics.thickness_centers, 1) / length(individual.x) * 100),
       sprintf('算法稳定性: %.1f%%', mean(stability_scores))
   };
   
   text(0.1, 0.8, summary_info{1}, 'Units', 'normalized', 'FontSize', 11);
   text(0.1, 0.6, summary_info{2}, 'Units', 'normalized', 'FontSize', 11);
   text(0.1, 0.4, summary_info{3}, 'Units', 'normalized', 'FontSize', 11);
   text(0.1, 0.2, summary_info{4}, 'Units', 'normalized', 'FontSize', 11, 'FontWeight', 'bold');
   
   set(gca, 'XTick', [], 'YTick', []);
   title('优化总结');
   box on;
   
   fprintf('可视化完成。共生成了3个主要图表，包含稳定性分析报告。\n');
   fprintf('✅ 算法整体稳定性评分: %.1f%%\n', mean(stability_scores));
   if mean(stability_scores) >= 80
       fprintf('🎉 优化算法表现优秀，收敛稳定！\n');
   elseif mean(stability_scores) >= 60
       fprintf('👍 优化算法表现良好，基本稳定。\n');
   else
       fprintf('⚠️  优化算法需要进一步调整参数以提高稳定性。\n');
   end
end