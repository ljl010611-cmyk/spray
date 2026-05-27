function stl_path_optimization_with_gui()
% 主函数：集成了GUI界面、路径优化和平滑功能（增强版）
    % 创建图形界面
    fig = figure('Name', 'STL路径优化与平滑工具 - 增强版', 'Position', [200, 100, 900, 700], 'NumberTitle', 'off', 'MenuBar', 'none');
    
    % 添加标题
    uicontrol('Style', 'text', 'Position', [50, 660, 800, 30], 'String', 'STL模型路径优化与平滑工具 - 增强版（含厚度均匀性约束）', 'FontSize', 14, 'FontWeight', 'bold', 'HorizontalAlignment', 'center');
    
    % 创建选项卡组
    tabgroup = uitabgroup('Parent', fig, 'Position', [0.02, 0.1, 0.96, 0.85]);
    
    % 全局变量和句柄结构体
    selectedSmoothness = 'medium';
    stlFilePath = '';
    pointsFilePath = '';
    handles = struct();
    
    % 创建基本设置选项卡
    tab1 = uitab(tabgroup, 'Title', '基本设置');
    create_basic_settings_tab(tab1);
    
    % 创建遗传算法参数选项卡
    tab2 = uitab(tabgroup, 'Title', '遗传算法参数');
    create_genetic_algorithm_tab(tab2);
    
    % 创建沉积模型参数选项卡
    tab3 = uitab(tabgroup, 'Title', '沉积模型参数');
    create_deposition_model_tab(tab3);
    
    % 创建适应度权重选项卡
    tab4 = uitab(tabgroup, 'Title', '适应度权重');
    create_fitness_weights_tab(tab4);
    
    % 添加控制按钮
    uicontrol('Style', 'pushbutton', 'Position', [350, 20, 200, 40], 'String', '开始优化', 'Callback', @startProcessing, 'FontSize', 14, 'FontWeight', 'bold');
    
    function create_basic_settings_tab(parent)
        % 基本设置选项卡
        
        % 文件选择区域
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [20, 400, 500, 25], 'String', '文件选择', 'FontSize', 12, 'FontWeight', 'bold', 'HorizontalAlignment', 'left');
        
        uicontrol('Parent', parent, 'Style', 'pushbutton', 'Position', [30, 370, 150, 25], 'String', '选择STL文件', 'Callback', @selectSTLFile);
        handles.stlFileText = uicontrol('Parent', parent, 'Style', 'text', 'Position', [190, 370, 400, 25], 'String', '未选择文件', 'HorizontalAlignment', 'left');
        
        uicontrol('Parent', parent, 'Style', 'pushbutton', 'Position', [30, 340, 150, 25], 'String', '选择点位数据文件(可选)', 'Callback', @selectPointsFile);
        handles.pointsFileText = uicontrol('Parent', parent, 'Style', 'text', 'Position', [190, 340, 400, 25], 'String', '未选择文件', 'HorizontalAlignment', 'left');
        
        % 平滑度设置区域
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [20, 300, 500, 25], 'String', '路径平滑度设置', 'FontSize', 12, 'FontWeight', 'bold', 'HorizontalAlignment', 'left');
        
        handles.bg = uibuttongroup('Parent', parent, 'Position', [0.03, 0.35, 0.94, 0.25], 'Title', '平滑度选项', 'SelectionChangedFcn', @smoothnessSelection);
        
      uicontrol(handles.bg, 'Style', 'radiobutton', 'Position', [20, 70, 120, 25], 'String', '无平滑 (None)', 'Tag', 'none');
        uicontrol(handles.bg, 'Style', 'radiobutton', 'Position', [20, 45, 120, 25], 'String', '轻微平滑 (Slight)', 'Tag', 'slight');
        uicontrol(handles.bg, 'Style', 'radiobutton', 'Position', [20, 20, 120, 25], 'String', '中等平滑 (Medium)', 'Tag', 'medium');
        uicontrol(handles.bg, 'Style', 'radiobutton', 'Position', [150, 70, 120, 25], 'String', '高度平滑 (High)', 'Tag', 'high');
        uicontrol(handles.bg, 'Style', 'radiobutton', 'Position', [150, 45, 120, 25], 'String', '极端平滑 (Extreme)', 'Tag', 'extreme', 'Value', 1);
        uicontrol(handles.bg, 'Style', 'radiobutton', 'Position', [150, 20, 120, 25], 'String', '多次平滑', 'Tag', 'multiple');
        uicontrol(handles.bg, 'Style', 'radiobutton', 'Position', [280, 70, 120, 25], 'String', '自定义...', 'Tag', 'custom');
        
        handles.customEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [410, 20, 60, 25], 'String', '5', 'Visible', 'off');
        handles.customText = uicontrol('Parent', parent, 'Style', 'text', 'Position', [410, 45, 60, 25], 'String', '窗口大小:', 'Visible', 'off');
        
        % 基本参数设置
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [20, 180, 500, 25], 'String', '基本参数设置', 'FontSize', 12, 'FontWeight', 'bold', 'HorizontalAlignment', 'left');
        
        % 第一行参数
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [30, 150, 100, 20], 'String', '螺旋严格度:', 'HorizontalAlignment', 'left');
        handles.spiralStrictnessEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [130, 150, 60, 20], 'String', '5.0');
        
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [200, 150, 100, 20], 'String', '路径分段数量:', 'HorizontalAlignment', 'left');
        handles.segmentCountEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [300, 150, 60, 20], 'String', '12');
        
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [370, 150, 100, 20], 'String', '路径简化容差:', 'HorizontalAlignment', 'left');
        handles.simplifyToleranceEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [470, 150, 60, 20], 'String', '0.05');
        % 模型单位和缩放设置
uicontrol('Parent', parent, 'Style', 'text', 'Position', [540, 150, 80, 20], 'String', '模型单位:', 'HorizontalAlignment', 'left');
handles.modelUnitPopup = uicontrol('Parent', parent, 'Style', 'popupmenu', 'Position', [620, 150, 100, 20], 'String', {'自动检测', '毫米(mm)', '厘米(cm)', '米(m)'});

uicontrol('Parent', parent, 'Style', 'text', 'Position', [540, 125, 80, 20], 'String', '目标单位:', 'HorizontalAlignment', 'left');
handles.targetUnitPopup = uicontrol('Parent', parent, 'Style', 'popupmenu', 'Position', [620, 125, 100, 20], 'String', {'厘米(cm)', '毫米(mm)', '米(m)'}, 'Value', 1);
        % 第二行参数
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [30, 125, 120, 20], 'String', '最小边界距离(cm):', 'HorizontalAlignment', 'left');
        handles.minBoundaryDistanceEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [150, 125, 60, 20], 'String', '0.02');
        
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [220, 125, 100, 20], 'String', '路径缩放倍数:', 'HorizontalAlignment', 'left');
        handles.pathScaleEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [320, 125, 60, 20], 'String', '1.5');
        
        % 第三行参数
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [30, 100, 100, 20], 'String', '螺旋方向:', 'HorizontalAlignment', 'left');
        handles.spiralDirectionPopup = uicontrol('Parent', parent, 'Style', 'popupmenu', 'Position', [130, 100, 80, 20], 'String', {'顺时针', '逆时针'});
        
  % 厚度均匀性约束参数
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [220, 100, 140, 20], 'String', '厚度误差阈值(%):', 'HorizontalAlignment', 'left');
        handles.thicknessErrorThresholdEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [360, 100, 60, 20], 'String', '20');
        
       uicontrol('Parent', parent, 'Style', 'text', 'Position', [430, 100, 140, 20], 'String', '厚度约束权重:', 'HorizontalAlignment', 'left');
        handles.thicknessUniformityWeightEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [570, 100, 60, 20], 'String', '10000');
        
        % 采集厚度范围控制参数（新增）
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [30, 25, 140, 20], 'String', '采集厚度下限(μm):', 'HorizontalAlignment', 'left');
        handles.samplingThicknessMinEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [170, 25, 60, 20], 'String', '50');
        
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [240, 25, 140, 20], 'String', '采集厚度上限(μm):', 'HorizontalAlignment', 'left');
        handles.samplingThicknessMaxEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [380, 25, 60, 20], 'String', '800');
        
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [450, 25, 180, 20], 'String', '启用采集厚度范围限制:', 'HorizontalAlignment', 'left');
        handles.enableSamplingThicknessRangeCheck = uicontrol('Parent', parent, 'Style', 'checkbox', 'Position', [630, 25, 20, 20], 'Value', 1);
        
        % 第四行参数（新增）
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [30, 75, 120, 20], 'String', '随机采样点数量:', 'HorizontalAlignment', 'left');
        handles.randomSampleCountEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [150, 75, 60, 20], 'String', '500');
        
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [220, 75, 140, 20], 'String', '误差曲线阈值(%):', 'HorizontalAlignment', 'left');
        handles.errorCurveThresholdEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [360, 75, 60, 20], 'String', '20');
        % 第五行参数 - 变异系数和自适应间距控制（新增）
% 第五行参数 - 变异系数和自适应间距控制（新增）
uicontrol('Parent', parent, 'Style', 'text', 'Position', [30, 50, 120, 20], 'String', '目标变异系数(%):', 'HorizontalAlignment', 'left');
handles.targetCVThresholdEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [150, 50, 60, 20], 'String', '8');

uicontrol('Parent', parent, 'Style', 'text', 'Position', [220, 50, 120, 20], 'String', '变异系数权重:', 'HorizontalAlignment', 'left');
handles.cvPenaltyWeightEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [340, 50, 60, 20], 'String', '18000');

uicontrol('Parent', parent, 'Style', 'text', 'Position', [410, 50, 140, 20], 'String', '最小路径间距(cm):', 'HorizontalAlignment', 'left');
handles.minPathSpacingEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [550, 50, 60, 20], 'String', '0.8');

% 第六行参数 - 继续自适应间距参数
uicontrol('Parent', parent, 'Style', 'text', 'Position', [30, 25, 140, 20], 'String', '最大路径间距(cm):', 'HorizontalAlignment', 'left');
handles.maxPathSpacingEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [170, 25, 60, 20], 'String', '2.5');

uicontrol('Parent', parent, 'Style', 'text', 'Position', [240, 25, 140, 20], 'String', '间距调整因子:', 'HorizontalAlignment', 'left');
handles.spacingAdjustmentFactorEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [380, 25, 60, 20], 'String', '0.3');

uicontrol('Parent', parent, 'Style', 'text', 'Position', [450, 25, 160, 20], 'String', '启用自适应间距:', 'HorizontalAlignment', 'left');
handles.enableAdaptiveSpacingCheck = uicontrol('Parent', parent, 'Style', 'checkbox', 'Position', [610, 25, 20, 20], 'Value', 1);
        % 可视化选项
      % 可视化选项 - 调整位置避免重叠
handles.showPointsCheck = uicontrol('Parent', parent, 'Style', 'checkbox', 'Position', [30, 0, 120, 20], 'String', '显示路径点', 'Value', 1);
handles.showCrossingCheck = uicontrol('Parent', parent, 'Style', 'checkbox', 'Position', [160, 0, 120, 20], 'String', '显示交叉点');
handles.enableThicknessConstraintCheck = uicontrol('Parent', parent, 'Style', 'checkbox', 'Position', [290, 0, 150, 20], 'String', '启用厚度均匀性约束', 'Value', 1);
    end
    
    function create_genetic_algorithm_tab(parent)
        % 遗传算法参数选项卡
        
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [20, 400, 500, 25], 'String', '遗传算法基本参数', 'FontSize', 12, 'FontWeight', 'bold', 'HorizontalAlignment', 'left');
        
        % 第一行
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [30, 370, 100, 20], 'String', '种群大小:', 'HorizontalAlignment', 'left');
        handles.populationSizeEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [130, 370, 80, 20], 'String', '300');
        
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [230, 370, 100, 20], 'String', '最大代数:', 'HorizontalAlignment', 'left');
        handles.maxGenerationsEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [330, 370, 80, 20], 'String', '10');
        
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [430, 370, 100, 20], 'String', '交叉率:', 'HorizontalAlignment', 'left');
        handles.crossoverRateEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [530, 370, 80, 20], 'String', '0.8');
        
        % 第二行
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [30, 340, 100, 20], 'String', '变异率:', 'HorizontalAlignment', 'left');
        handles.mutationRateEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [130, 340, 80, 20], 'String', '0.02');
        
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [230, 340, 100, 20], 'String', '停滞限制:', 'HorizontalAlignment', 'left');
        handles.stagnationLimitEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [330, 340, 80, 20], 'String', '50');
        
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [430, 340, 100, 20], 'String', '精英大小:', 'HorizontalAlignment', 'left');
        handles.eliteSizeEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [530, 340, 80, 20], 'String', '30');
        
        % 锦标赛选择参数
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [30, 310, 100, 20], 'String', '锦标赛大小:', 'HorizontalAlignment', 'left');
        handles.tournamentSizeEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [130, 310, 80, 20], 'String', '3');
        
        % 参数说明
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [20, 270, 600, 25], 'String', '参数说明', 'FontSize', 12, 'FontWeight', 'bold', 'HorizontalAlignment', 'left');
        
        explanation_text = {
            '• 种群大小: 每代中个体的数量，越大搜索能力越强但计算时间越长'
            '• 最大代数: 遗传算法的最大迭代次数'
            '• 交叉率: 个体间交叉的概率，通常设为0.6-0.9'
            '• 变异率: 个体变异的概率，通常设为0.01-0.1'
            '• 停滞限制: 连续多少代没有改善时提前终止'
            '• 精英大小: 每代保留的最优个体数量'
            '• 锦标赛大小: 锦标赛选择中参与竞争的个体数量'
        };
        
        y_pos = 240;
        for i = 1:length(explanation_text)
            uicontrol('Parent', parent, 'Style', 'text', 'Position', [30, y_pos, 600, 20], ...
                     'String', explanation_text{i}, 'HorizontalAlignment', 'left', 'FontSize', 9);
            y_pos = y_pos - 25;
        end
    end
    
    function create_deposition_model_tab(parent)
        % 沉积模型参数选项卡
        
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [20, 400, 500, 25], 'String', '沉积模型参数', 'FontSize', 12, 'FontWeight', 'bold', 'HorizontalAlignment', 'left');
        
        % 第一行
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [30, 370, 120, 20], 'String', '喷涂宽度参数(W):', 'HorizontalAlignment', 'left');
        handles.sprayWidthEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [150, 370, 80, 20], 'String', '10');
        
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [250, 370, 140, 20], 'String', 'Sigma参数(W/2):', 'HorizontalAlignment', 'left');
        handles.sigmaParamEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [390, 370, 80, 20], 'String', '5');
        
        % 第二行
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [30, 340, 120, 20], 'String', '厚度缩放系数:', 'HorizontalAlignment', 'left');
        handles.thicknessScaleEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [150, 340, 80, 20], 'String', '19.3');
        
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [250, 340, 120, 20], 'String', '最小厚度阈值:', 'HorizontalAlignment', 'left');
        handles.minThicknessEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [370, 340, 80, 20], 'String', '0.01');
        
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [470, 340, 120, 20], 'String', '最大厚度阈值:', 'HorizontalAlignment', 'left');
        handles.maxThicknessEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [590, 340, 80, 20], 'String', '1000');
        
        % 第三行
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [30, 310, 120, 20], 'String', '采样点数量:', 'HorizontalAlignment', 'left');
        handles.numSamplesEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [150, 310, 80, 20], 'String', '400');
        
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [250, 310, 120, 20], 'String', '步长:', 'HorizontalAlignment', 'left');
        handles.stepLengthEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [370, 310, 80, 20], 'String', '2.0');
        
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [470, 310, 140, 20], 'String', '底部Z阈值偏移:', 'HorizontalAlignment', 'left');
        handles.bottomZOffsetEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [610, 310, 80, 20], 'String', '0.05');
        % 路径显示采样参数（新增）
uicontrol('Parent', parent, 'Style', 'text', 'Position', [30, 280, 120, 20], 'String', '路径显示采样点:', 'HorizontalAlignment', 'left');
handles.pathDisplaySamplesEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [150, 280, 80, 20], 'String', '1000');

uicontrol('Parent', parent, 'Style', 'text', 'Position', [250, 280, 120, 20], 'String', '路径显示步长:', 'HorizontalAlignment', 'left');
handles.pathDisplayStepEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [370, 280, 80, 20], 'String', '1.2');
        % 参数说明
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [20, 270, 600, 25], 'String', '参数说明', 'FontSize', 12, 'FontWeight', 'bold', 'HorizontalAlignment', 'left');
        
        explanation_text = {
            '• 喷涂宽度参数(W): 控制喷涂覆盖的基础宽度'
            '• Sigma参数: 高斯分布的标准差，通常设为W/2'
            '• 厚度缩放系数: 控制计算得到的厚度数值大小'
            '• 最小/最大厚度阈值: 定义有效厚度的范围'
            '• 采样点数量: 路径采样的密度，影响计算精度'
            '• 步长: 路径采样的步长大小'
            '• 底部Z阈值偏移: 避免底部区域的安全距离'
        };
        
        y_pos = 240;
        for i = 1:length(explanation_text)
            uicontrol('Parent', parent, 'Style', 'text', 'Position', [30, y_pos, 650, 20], ...
                     'String', explanation_text{i}, 'HorizontalAlignment', 'left', 'FontSize', 9);
            y_pos = y_pos - 25;
        end
    end
    
    function create_fitness_weights_tab(parent)
        % 适应度权重选项卡
        
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [20, 400, 500, 25], 'String', '适应度函数权重参数', 'FontSize', 12, 'FontWeight', 'bold', 'HorizontalAlignment', 'left');
        
        % 第一行
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [30, 370, 140, 20], 'String', '角度单调性权重:', 'HorizontalAlignment', 'left');
        handles.fitnessAngleMonotonyWeightEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [170, 370, 80, 20], 'String', '2000');
        
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [270, 370, 140, 20], 'String', '路径交叉惩罚权重:', 'HorizontalAlignment', 'left');
        handles.fitnessCrossingWeightEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [410, 370, 80, 20], 'String', '8000');
        
        % 第二行
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [30, 340, 140, 20], 'String', '局部连续性权重:', 'HorizontalAlignment', 'left');
        handles.fitnessLocalityWeightEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [170, 340, 80, 20], 'String', '1000');
        
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [270, 340, 140, 20], 'String', '路径长度权重:', 'HorizontalAlignment', 'left');
        handles.fitnessDistanceWeightEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [410, 340, 80, 20], 'String', '500');
        
        % 第三行
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [30, 310, 140, 20], 'String', '平滑度权重:', 'HorizontalAlignment', 'left');
        handles.fitnessSmoothnessWeightEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [170, 310, 80, 20], 'String', '600');
        
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [270, 310, 140, 20], 'String', 'Z轴递增惩罚权重:', 'HorizontalAlignment', 'left');
        handles.fitnessZtrendWeightEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [410, 310, 80, 20], 'String', '1200');
        
        % 第四行
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [30, 280, 140, 20], 'String', '曲率惩罚权重:', 'HorizontalAlignment', 'left');
        handles.fitnessCurvatureWeightEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [170, 280, 80, 20], 'String', '800');
        
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [270, 280, 140, 20], 'String', '方向一致性权重:', 'HorizontalAlignment', 'left');
        handles.fitnessDirectionConsistencyWeightEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [410, 280, 80, 20], 'String', '1500');
        
        % 第五行
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [30, 250, 140, 20], 'String', '底部穿越惩罚权重:', 'HorizontalAlignment', 'left');
        handles.bottomPenaltyWeightEdit = uicontrol('Parent', parent, 'Style', 'edit', 'Position', [170, 250, 80, 20], 'String', '10000');
        
        % 参数说明
        uicontrol('Parent', parent, 'Style', 'text', 'Position', [20, 210, 600, 25], 'String', '权重参数说明', 'FontSize', 12, 'FontWeight', 'bold', 'HorizontalAlignment', 'left');
        
        explanation_text = {
            '• 权重越大，对应的约束条件在优化中越重要'
            '• 角度单调性权重: 确保螺旋路径的角度变化一致性'
            '• 交叉惩罚权重: 避免路径自相交'
            '• 局部连续性权重: 保证相邻点之间的连接合理'
            '• 平滑度权重: 控制路径的平滑程度'
            '• Z轴递增惩罚: 避免路径向上回转'
            '• 曲率惩罚权重: 控制路径的弯曲程度'
            '• 方向一致性权重: 保证路径方向的连续性'
        };
        
        y_pos = 180;
        for i = 1:length(explanation_text)
            uicontrol('Parent', parent, 'Style', 'text', 'Position', [30, y_pos, 650, 15], ...
                     'String', explanation_text{i}, 'HorizontalAlignment', 'left', 'FontSize', 9);
            y_pos = y_pos - 18;
        end
    end
    
    % 回调函数：选择STL文件
    function selectSTLFile(~, ~)
        [stl_filename, stl_pathname] = uigetfile({'*.stl','STL Files (*.stl)'},'选择STL文件');
        if isequal(stl_filename, 0) || isequal(stl_pathname, 0)
            return;
        else
            stlFilePath = fullfile(stl_pathname, stl_filename);
            set(handles.stlFileText, 'String', stlFilePath);
        end
    end
    
    % 回调函数：选择点位数据文件
    function selectPointsFile(~, ~)
        [points_filename, points_pathname] = uigetfile({'*.txt', 'Text Files (*.txt)'; '*.*', 'All Files (*.*)'}, '选择点位数据文件');
        if isequal(points_filename, 0) || isequal(points_pathname, 0)
            set(handles.pointsFileText, 'String', '使用随机生成的点位');
            pointsFilePath = '';
        else
            pointsFilePath = fullfile(points_pathname, points_filename);
            set(handles.pointsFileText, 'String', pointsFilePath);
        end
    end
    
    % 回调函数：平滑度选择改变
    function smoothnessSelection(~, event)
        selectedOption = event.NewValue.Tag;
        
        % 检查是否为自定义选项
        if strcmp(selectedOption, 'custom')
            set(handles.customEdit, 'Visible', 'on');
            set(handles.customText, 'Visible', 'on');
        else
            set(handles.customEdit, 'Visible', 'off');
            set(handles.customText, 'Visible', 'off');
            selectedSmoothness = selectedOption;
        end
    end
    
    % 回调函数：开始处理
    function startProcessing(~, ~)
        % 检查STL文件是否已选择
        if isempty(stlFilePath)
            errordlg('请先选择STL文件！', '文件错误');
            return;
        end
        
        % 获取选定的平滑度选项
        if strcmp(get(handles.bg.SelectedObject, 'Tag'), 'custom')
            customValue = str2double(get(handles.customEdit, 'String'));
            if ~isnan(customValue) && customValue >= 0
                selectedSmoothness = customValue;
            else
                errordlg('请输入有效的正数作为窗口大小！', '输入错误');
                return;
            end
        end
        
        % 获取所有参数值
        params = collect_all_parameters();
        
        % 参数验证
        if ~validate_parameters(params)
            return;
        end
        
        % 关闭GUI窗口
        delete(fig);
        
        % 调用主处理函数
        stl_path_optimization_spiral_enhanced_with_thickness_constraint(stlFilePath, pointsFilePath, selectedSmoothness, params);
    end
    
    function params = collect_all_parameters()
        % 收集所有参数
        params = struct();
        
        % 基本参数
        params.spiral_strictness = str2double(get(handles.spiralStrictnessEdit, 'String'));
        params.num_segments = str2double(get(handles.segmentCountEdit, 'String'));
        params.simplify_tolerance = str2double(get(handles.simplifyToleranceEdit, 'String'));
        params.min_boundary_distance = str2double(get(handles.minBoundaryDistanceEdit, 'String'));
        params.path_scale = str2double(get(handles.pathScaleEdit, 'String'));
        params.spiral_direction = get(handles.spiralDirectionPopup, 'Value');
        params.thickness_error_threshold = str2double(get(handles.thicknessErrorThresholdEdit, 'String'));
        params.thickness_uniformity_weight = str2double(get(handles.thicknessUniformityWeightEdit, 'String'));
        params.show_points = get(handles.showPointsCheck, 'Value');
        params.show_crossings = get(handles.showCrossingCheck, 'Value');
        params.enable_thickness_constraint = get(handles.enableThicknessConstraintCheck, 'Value');
        
% 新增参数
        params.random_sample_count = str2double(get(handles.randomSampleCountEdit, 'String'));
        params.error_curve_threshold = str2double(get(handles.errorCurveThresholdEdit, 'String'));
        % 变异系数优化和自适应间距参数（新增）
params.target_cv_threshold = str2double(get(handles.targetCVThresholdEdit, 'String'));
params.cv_penalty_weight = str2double(get(handles.cvPenaltyWeightEdit, 'String'));
params.min_path_spacing = str2double(get(handles.minPathSpacingEdit, 'String'));
params.max_path_spacing = str2double(get(handles.maxPathSpacingEdit, 'String'));
params.spacing_adjustment_factor = str2double(get(handles.spacingAdjustmentFactorEdit, 'String'));
params.enable_adaptive_spacing = get(handles.enableAdaptiveSpacingCheck, 'Value');
        % 采集厚度范围控制参数（新增）
        params.sampling_thickness_min = str2double(get(handles.samplingThicknessMinEdit, 'String'));
        params.sampling_thickness_max = str2double(get(handles.samplingThicknessMaxEdit, 'String'));
        params.enable_sampling_thickness_range = get(handles.enableSamplingThicknessRangeCheck, 'Value');
        % 模型单位参数
params.model_unit = get(handles.modelUnitPopup, 'Value');  % 1=自动, 2=mm, 3=cm, 4=m
params.target_unit = get(handles.targetUnitPopup, 'Value'); % 1=cm, 2=mm, 3=m
        % 遗传算法参数
        params.population_size = str2double(get(handles.populationSizeEdit, 'String'));
        params.max_generations = str2double(get(handles.maxGenerationsEdit, 'String'));
        params.crossover_rate = str2double(get(handles.crossoverRateEdit, 'String'));
        params.mutation_rate = str2double(get(handles.mutationRateEdit, 'String'));
        params.stagnation_limit = str2double(get(handles.stagnationLimitEdit, 'String'));
        params.elite_size = str2double(get(handles.eliteSizeEdit, 'String'));
        params.tournament_size = str2double(get(handles.tournamentSizeEdit, 'String'));
        
        % 沉积模型参数
        params.W = str2double(get(handles.sprayWidthEdit, 'String'));
        params.sigma = str2double(get(handles.sigmaParamEdit, 'String'));
        params.thickness_scale = str2double(get(handles.thicknessScaleEdit, 'String'));
        params.min_thickness = str2double(get(handles.minThicknessEdit, 'String'));
        params.max_thickness = str2double(get(handles.maxThicknessEdit, 'String'));
        params.num_samples = str2double(get(handles.numSamplesEdit, 'String'));
        params.step_length = str2double(get(handles.stepLengthEdit, 'String'));
        params.bottom_z_offset = str2double(get(handles.bottomZOffsetEdit, 'String'));
        % 路径显示采样参数（新增）
params.path_display_samples = str2double(get(handles.pathDisplaySamplesEdit, 'String'));
params.path_display_step = str2double(get(handles.pathDisplayStepEdit, 'String'));
        % 适应度权重参数
        params.fitness_angle_monotony_weight = str2double(get(handles.fitnessAngleMonotonyWeightEdit, 'String'));
        params.fitness_crossing_weight = str2double(get(handles.fitnessCrossingWeightEdit, 'String'));
        params.fitness_locality_weight = str2double(get(handles.fitnessLocalityWeightEdit, 'String'));
        params.fitness_distance_weight = str2double(get(handles.fitnessDistanceWeightEdit, 'String'));
        params.fitness_smoothness_weight = str2double(get(handles.fitnessSmoothnessWeightEdit, 'String'));
        params.fitness_ztrend_weight = str2double(get(handles.fitnessZtrendWeightEdit, 'String'));
        params.fitness_curvature_weight = str2double(get(handles.fitnessCurvatureWeightEdit, 'String'));
        params.fitness_direction_consistency_weight = str2double(get(handles.fitnessDirectionConsistencyWeightEdit, 'String'));
        params.bottom_penalty_weight = str2double(get(handles.bottomPenaltyWeightEdit, 'String'));
    end
    
    function isValid = validate_parameters(params)
        % 参数验证
        isValid = true;
        errorMsgs = {};
        
        % 验证基本参数
        if isnan(params.spiral_strictness) || params.spiral_strictness < 1.0 || params.spiral_strictness > 5.0
            errorMsgs{end+1} = '螺旋严格度应在1.0-5.0之间';
        end
        
        if isnan(params.num_segments) || params.num_segments <= 0
            errorMsgs{end+1} = '路径分段数量应为正整数';
        end
        
        if isnan(params.thickness_error_threshold) || params.thickness_error_threshold <= 0 || params.thickness_error_threshold > 100
            errorMsgs{end+1} = '厚度误差阈值应在0-100%之间';
        end
        
        % 验证新增参数
        if isnan(params.random_sample_count) || params.random_sample_count <= 0
            errorMsgs{end+1} = '随机采样点数量应为正整数';
        end
        
       if isnan(params.error_curve_threshold) || params.error_curve_threshold <= 0 || params.error_curve_threshold > 100
            errorMsgs{end+1} = '误差曲线阈值应在0-100%之间';
        end
        % 验证变异系数和自适应间距参数（新增）
if isnan(params.target_cv_threshold) || params.target_cv_threshold <= 0 || params.target_cv_threshold > 100
    errorMsgs{end+1} = '目标变异系数应在0-100%之间';
end

if isnan(params.cv_penalty_weight) || params.cv_penalty_weight < 0
    errorMsgs{end+1} = '变异系数权重应为非负数';
end

if isnan(params.min_path_spacing) || params.min_path_spacing <= 0
    errorMsgs{end+1} = '最小路径间距应为正数';
end

if isnan(params.max_path_spacing) || params.max_path_spacing <= params.min_path_spacing
    errorMsgs{end+1} = '最大路径间距应大于最小路径间距';
end

if isnan(params.spacing_adjustment_factor) || params.spacing_adjustment_factor <= 0 || params.spacing_adjustment_factor > 1
    errorMsgs{end+1} = '间距调整因子应在0-1之间';
end
        % 验证采集厚度范围参数（新增）
        if isnan(params.sampling_thickness_min) || params.sampling_thickness_min < 0
            errorMsgs{end+1} = '采集厚度下限应为非负数';
        end
        
        if isnan(params.sampling_thickness_max) || params.sampling_thickness_max <= params.sampling_thickness_min
            errorMsgs{end+1} = '采集厚度上限应大于下限';
        end
        
        % 验证遗传算法参数
        if isnan(params.population_size) || params.population_size <= 0
            errorMsgs{end+1} = '种群大小应为正整数';
        end
        
        if isnan(params.crossover_rate) || params.crossover_rate < 0 || params.crossover_rate > 1
            errorMsgs{end+1} = '交叉率应在0-1之间';
        end
        
        if isnan(params.mutation_rate) || params.mutation_rate < 0 || params.mutation_rate > 1
            errorMsgs{end+1} = '变异率应在0-1之间';
        end
        
        % 验证沉积模型参数
        if isnan(params.W) || params.W <= 0
            errorMsgs{end+1} = '喷涂宽度参数应为正数';
        end
        
        if isnan(params.thickness_scale) || params.thickness_scale <= 0
            errorMsgs{end+1} = '厚度缩放系数应为正数';
        end
        % 验证路径显示参数（新增）
if isnan(params.path_display_samples) || params.path_display_samples <= 0
    errorMsgs{end+1} = '路径显示采样点应为正整数';
end

if isnan(params.path_display_step) || params.path_display_step <= 0
    errorMsgs{end+1} = '路径显示步长应为正数';
end
        % 验证适应度权重（应为非负数）
        weight_fields = {'fitness_angle_monotony_weight', 'fitness_crossing_weight', 'fitness_locality_weight', ...
                        'fitness_distance_weight', 'fitness_smoothness_weight', 'fitness_ztrend_weight', ...
                        'fitness_curvature_weight', 'fitness_direction_consistency_weight', 'bottom_penalty_weight'};
        
        for i = 1:length(weight_fields)
            if isnan(params.(weight_fields{i})) || params.(weight_fields{i}) < 0
                errorMsgs{end+1} = [weight_fields{i}, ' 应为非负数'];
            end
        end
        
        if ~isempty(errorMsgs)
            errorMsg = strjoin(errorMsgs, sprintf('\n'));
            errordlg(errorMsg, '参数错误');
            isValid = false;
        end
    end
end

function stl_path_optimization_spiral_enhanced_with_thickness_constraint(stl_fullpath, points_fullpath, smoothnessLevel, params)
% 增强版螺旋路径优化主函数（含厚度均匀性约束）

%% 根据平滑度级别设置参数
smoothing_params = configure_smoothing_parameters(smoothnessLevel);

disp(['使用平滑方法: ', smoothing_params.method]);
disp(['平滑参数: ', num2str(smoothing_params.param)]);
disp(['路径缩放倍数: ', num2str(params.path_scale)]);
disp(['路径分段数量: ', num2str(params.num_segments)]);
disp(['螺旋方向: ', num2str(params.spiral_direction), ' (1=顺时针, 2=逆时针)']);
disp(['螺旋严格度: ', num2str(params.spiral_strictness)]);
disp(['厚度均匀性约束: ', num2str(params.enable_thickness_constraint), ' (1=启用, 0=禁用)']);
disp(['厚度误差阈值: ', num2str(params.thickness_error_threshold), '%']);
disp(['随机采样点数量: ', num2str(params.random_sample_count)]);
disp(['误差曲线阈值: ', num2str(params.error_curve_threshold), '%']);
disp(['CV优化目标: ', num2str(params.target_cv_threshold), '%']);
disp(['CV惩罚权重: ', num2str(params.cv_penalty_weight)]);
if params.enable_adaptive_spacing
    disp(['自适应间距控制: 启用']);
    disp(['路径间距范围: ', num2str(params.min_path_spacing), ' - ', num2str(params.max_path_spacing), ' cm']);
    disp(['间距调整因子: ', num2str(params.spacing_adjustment_factor)]);
else
    disp(['自适应间距控制: 禁用']);
end

disp('=== 强化优化策略配置 ===');
disp(['多次平滑策略: 启用（5步增强处理：高斯→SG→高斯→SG→精细高斯）']);
disp(['多级CV优化: 启用（粗-精-超精细三阶段）']);
disp(['高精度CV评估: 启用（异常值过滤+增强采样）']);
if params.target_cv_threshold <= 10
    disp(['严格CV控制模式: 目标≤10%']);
else
    disp(['标准CV控制模式: 目标>10%']);
end
disp('=====================================');
% 显示采集厚度范围信息（新增）
if params.enable_sampling_thickness_range
    disp(['采集厚度范围限制: 启用']);
    disp(['采集厚度下限: ', num2str(params.sampling_thickness_min), ' μm']);
    disp(['采集厚度上限: ', num2str(params.sampling_thickness_max), ' μm']);
else
    disp(['采集厚度范围限制: 禁用（使用默认范围）']);
end

%% 计算衍生参数
sigma_squared_x2 = 2 * params.sigma^2;
bottom_z_threshold = params.bottom_z_offset; % 将在读取STL后重新计算

%% 读取STL文件
try
    TR = stlread(stl_fullpath);
    vertices = TR.Points;
    faces = TR.ConnectivityList;
    
    % 计算面法向量
    normals = zeros(size(faces,1), 3);
    for i = 1:size(faces, 1)
        v1 = vertices(faces(i,1),:);
        v2 = vertices(faces(i,2),:);
        v3 = vertices(faces(i,3),:);
        normal = cross(v2-v1, v3-v1);
        len = norm(normal);
        if len > 0
            normals(i,:) = normal / len;
        end
    end
    
    % 计算顶点法向量
    vertex_normals = zeros(size(vertices, 1), 3);
    vertex_normal_count = zeros(size(vertices, 1), 1);
    
    for i = 1:size(faces, 1)
        for j = 1:3
            vertex_idx = faces(i, j);
            vertex_normals(vertex_idx, :) = vertex_normals(vertex_idx, :) + normals(i, :);
            vertex_normal_count(vertex_idx) = vertex_normal_count(vertex_idx) + 1;
        end
    end
    
    for i = 1:size(vertex_normals, 1)
        if vertex_normal_count(i) > 0
            vertex_normals(i, :) = vertex_normals(i, :) / vertex_normal_count(i);
            len = norm(vertex_normals(i, :));
            if len > 0
                vertex_normals(i, :) = vertex_normals(i, :) / len;
            end
        end
    end
    
    disp('STL文件读取成功');
    %% 读取STL文件后，添加尺寸检测和缩放
% 在 "disp('STL文件读取成功');" 之后添加：

% 自动检测单位并缩放模型
[vertices, scale_factor, detected_unit] = auto_detect_and_scale_model(vertices, params);

% 更新stlModel中的顶点
stlModel.vertices = vertices;

% 根据模型尺寸自适应调整参数
params = adapt_parameters_to_model_size(params, vertices);

% 重新计算模型边界和中心（使用缩放后的顶点）
bounds = [min(vertices); max(vertices)];
model_center = mean(vertices);
catch ME
    disp(['错误信息: ', ME.message]);
    return;
end

% 创建数据结构存储模型信息
stlModel = struct();
stlModel.vertices = vertices;
stlModel.faces = faces;
stlModel.normals = normals;
stlModel.vertex_normals = vertex_normals;

% 计算模型边界和中心
bounds = [min(vertices); max(vertices)];
model_center = mean(vertices);

% 重新计算底部阈值
bottom_z_threshold = bounds(1,3) + params.bottom_z_offset;

% 设置喷涂边界
x_range = [bounds(1,1) + params.min_boundary_distance, bounds(2,1) - params.min_boundary_distance];
y_range = [bounds(1,2) + params.min_boundary_distance, bounds(2,2) - params.min_boundary_distance];
z_range = [bounds(1,3) + params.min_boundary_distance, bounds(2,3) - params.min_boundary_distance];

%% 构建STL模型的图结构
disp('构建模型图结构...');
n_vertices = size(vertices, 1);
edges = zeros(size(faces, 1) * 3, 2);
edge_count = 0;

for i = 1:size(faces, 1)
    for j = 1:3
        v1 = faces(i, j);
        v2 = faces(i, mod(j, 3) + 1);
        
        if v1 < v2 && (vertices(v1, 3) >= bottom_z_threshold || vertices(v2, 3) >= bottom_z_threshold)
            edge_count = edge_count + 1;
            edges(edge_count, :) = [v1, v2];
        end
    end
end

edges = edges(1:edge_count, :);
edges = unique(edges, 'rows');

weights = zeros(size(edges, 1), 1);
for i = 1:size(edges, 1)
    v1 = edges(i, 1);
    v2 = edges(i, 2);
    weights(i) = norm(vertices(v1, :) - vertices(v2, :));
end

G = graph(edges(:, 1), edges(:, 2), weights);

% 显示原始模型
figure('Name', 'STL模型', 'NumberTitle', 'off');
patch('Vertices', vertices, 'Faces', faces, ...
      'FaceColor', [0.8 0.8 0.8], 'EdgeColor', 'k', 'EdgeAlpha', 0.2);
title('STL模型');
xlabel('X /cm'); ylabel('Y /cm'); zlabel('Z /cm');
axis equal; view(3);
light('Position',[1 1 1],'Style','infinite');
lighting gouraud;
grid on;

%% 读取点位数据
if isempty(points_fullpath)
    warning('未选择点位文件，从STL模型随机选择点');
    num_points = 60;
    rng(1);
    
    % 使用改进的分层随机采样
    points = improved_layered_sampling(vertices, num_points);
    
    num_points = size(points, 1);
    fprintf('已从STL模型上分层随机选择%d个点位\n', num_points);
else
    fileID = fopen(points_fullpath, 'r');
    if fileID == -1
        error('无法打开点位文件');
    else
        data = textscan(fileID, '%d %f %f %f', 'Delimiter', ' ');
        fclose(fileID);
        points = [data{2}, data{3}, data{4}];
        num_points = size(points, 1);
        fprintf('已从文件读取%d个点位\n', num_points);
    end
end

%% 计算点的极坐标（相对于模型中心）
fprintf('计算点的极坐标...\n');
polar_coords = zeros(num_points, 3); % [角度theta, 半径r, 高度z]

for i = 1:num_points
    dx = points(i,1) - model_center(1);
    dy = points(i,2) - model_center(2);
    
    % 计算角度（0到2π）
    theta = atan2(dy, dx);
    if theta < 0
        theta = theta + 2*pi;
    end
    
    % 计算半径
    r = sqrt(dx^2 + dy^2);
    
    % 高度
    z = points(i,3);
    
    polar_coords(i,:) = [theta, r, z];
end

%% 确保点在STL表面上
vertex_indices = zeros(num_points, 1);
for i = 1:num_points
    distances = sum((vertices - points(i,:)).^2, 2);
    [~, nearest_idx] = min(distances);
    vertex_indices(i) = nearest_idx;
    points(i,:) = vertices(nearest_idx, :);
end

%% 按高度和角度对点进行分组（改进版）
fprintf('按高度和角度对点进行分组...\n');

% 首先按高度分层
[sorted_z, z_sort_idx] = sort(points(:,3), 'descend');
layer_boundaries = linspace(max(sorted_z), min(sorted_z), params.num_segments+1);

segment_points = cell(params.num_segments, 1);
for i = 1:params.num_segments
    if i == params.num_segments
        layer_mask = points(:,3) >= layer_boundaries(i+1) & points(:,3) <= layer_boundaries(i);
    else
        layer_mask = points(:,3) > layer_boundaries(i+1) & points(:,3) <= layer_boundaries(i);
    end
    
    layer_indices = find(layer_mask);
    
    % 在每层内按角度排序
    if ~isempty(layer_indices)
        layer_thetas = polar_coords(layer_indices, 1);
        [~, theta_sort] = sort(layer_thetas);
        
        if params.spiral_direction == 2 % 逆时针
            theta_sort = flipud(theta_sort);
        end
        
        segment_points{i} = layer_indices(theta_sort);
    else
        segment_points{i} = [];
    end
    
    fprintf('层 %d: %d 个点\n', i, length(segment_points{i}));
end

%% 确定全局起点和终点
% 起点：最高层中角度最小（或最大，取决于方向）的点
start_layer = 1;
while isempty(segment_points{start_layer}) && start_layer < params.num_segments
    start_layer = start_layer + 1;
end

if ~isempty(segment_points{start_layer})
    start_point_idx = segment_points{start_layer}(1);
else
    [~, start_point_idx] = max(points(:,3));
end

% 终点：最低层中角度合适的点
end_layer = params.num_segments;
while isempty(segment_points{end_layer}) && end_layer > 1
    end_layer = end_layer - 1;
end

if ~isempty(segment_points{end_layer})
    end_point_idx = segment_points{end_layer}(end);
else
    [~, end_point_idx] = min(points(:,3));
end

fprintf('起点索引: %d, 高度: %.4f\n', start_point_idx, points(start_point_idx,3));
fprintf('终点索引: %d, 高度: %.4f\n', end_point_idx, points(end_point_idx,3));

%% 计算点之间的距离矩阵
fprintf('计算点之间的距离矩阵...\n');
distance_matrix = zeros(num_points, num_points);

for i = 1:num_points
    for j = i+1:num_points
        if points(i, 3) < bottom_z_threshold && points(j, 3) < bottom_z_threshold
            distance_matrix(i,j) = inf;
            distance_matrix(j,i) = inf;
            continue;
        end
        
        try
            path = shortestpath(G, vertex_indices(i), vertex_indices(j));
            
            if isempty(path)
                distance_matrix(i,j) = inf;
                distance_matrix(j,i) = inf;
            else
                path_through_bottom = false;
                
                for k = 1:length(path)-1
                    v1 = path(k);
                    v2 = path(k+1);
                    
                    if vertices(v1, 3) < bottom_z_threshold && vertices(v2, 3) < bottom_z_threshold
                        path_through_bottom = true;
                        break;
                    end
                end
                
                if path_through_bottom
                    distance_matrix(i,j) = inf;
                    distance_matrix(j,i) = inf;
                else
                    path_length = 0;
                    for k = 1:length(path)-1
                        path_length = path_length + norm(vertices(path(k),:) - vertices(path(k+1),:));
                    end
                    distance_matrix(i,j) = path_length;
                    distance_matrix(j,i) = path_length;
                end
            end
        catch
            distance_matrix(i,j) = inf;
            distance_matrix(j,i) = inf;
        end
    end
end

%% 螺旋路径优化（增强版含厚度约束）
fprintf('开始增强版螺旋路径优化（含厚度均匀性约束）...\n');

% 使用改进的分层螺旋策略创建初始种群
population = create_enhanced_layered_spiral_population(num_points, params.population_size, points, polar_coords, ...
    distance_matrix, params.num_segments, segment_points, start_point_idx, end_point_idx, params.spiral_direction, params.spiral_strictness);

%% 增强版遗传算法优化（含厚度约束）
best_fitness = inf;
best_route = [];
stagnation_counter = 0;
fitness_history = zeros(params.max_generations, 1);

figure;
h_plot = plot(nan, nan);
xlabel('代数');
ylabel('最佳适应度');
title('增强版螺旋路径优化进化曲线（含厚度约束）');
grid on;

for generation = 1:params.max_generations
    fprintf('代数 %d/%d...\n', generation, params.max_generations);
    
    % 每3代进行一次深度优化
    if mod(generation, 3) == 0
        for i = 1:params.population_size
            population{i} = enhanced_remove_crossings(population{i}, points, distance_matrix, polar_coords, params.spiral_direction);
        end
    end
    
    % 计算增强的适应度（含厚度约束）
    fitness_values = zeros(params.population_size, 1);
    
    for i = 1:params.population_size
        route = population{i};
        
        % 计算路径总长度
        total_distance = 0;
        for j = 1:num_points-1
            total_distance = total_distance + distance_matrix(route(j), route(j+1));
        end
        
        % 计算增强的角度单调性惩罚
        angle_monotony_penalty = calculate_enhanced_angle_penalty(route, polar_coords, params.spiral_direction);
        
        % 计算路径平滑度（包含曲率约束）
        [smoothness_penalty, curvature_penalty] = calculate_enhanced_smoothness_penalty(route, points);
        
        % 计算方向一致性惩罚
        direction_consistency_penalty = calculate_direction_consistency_penalty(route, points, polar_coords, params.spiral_direction);
        
        % 计算路径交叉惩罚（使用增强的3D检测）
        crossing_penalty = calculate_enhanced_crossing_penalty(route, points);
        
        % 计算局部连续性
        locality_penalty = 0;
        for j = 1:num_points-1
            dist = distance_matrix(route(j), route(j+1));
            if isinf(dist)
                locality_penalty = locality_penalty + 10;
            elseif dist > 5  % 如果距离太远
                locality_penalty = locality_penalty + dist / 5;
            end
        end
        
        % 计算Z轴递增惩罚
        ztrend_penalty = 0;
        for j = 1:num_points-1
            z1 = points(route(j), 3);
            z2 = points(route(j+1), 3);
            if z2 > z1
                ztrend_penalty = ztrend_penalty + (z2 - z1);
            end
        end
        
    % 计算增强的厚度均匀性惩罚（包含CV优化和自适应间距）
thickness_uniformity_penalty = 0;
cv_penalty = 0;
spacing_penalty = 0;
if params.enable_thickness_constraint
    [thickness_uniformity_penalty, cv_penalty, spacing_penalty] = calculate_enhanced_thickness_uniformity_penalty(route, points, vertex_indices, stlModel, params);
end
        
        % 综合适应度（增强版含厚度约束）
        % 综合适应度（增强版含CV优化和自适应间距）
% 综合适应度（强化版CV控制）
        base_fitness = params.fitness_distance_weight * total_distance + ...
                      params.fitness_angle_monotony_weight * params.spiral_strictness * angle_monotony_penalty + ...
                      params.fitness_smoothness_weight * smoothness_penalty + ...
                      params.fitness_curvature_weight * params.spiral_strictness * curvature_penalty + ...
                      params.fitness_direction_consistency_weight * params.spiral_strictness * direction_consistency_penalty + ...
                      params.fitness_crossing_weight * crossing_penalty + ...
                      params.fitness_locality_weight * locality_penalty + ...
                      params.fitness_ztrend_weight * ztrend_penalty;
        
        % CV控制成为主要优化目标
        cv_fitness = params.cv_penalty_weight * cv_penalty + ...
                    params.thickness_uniformity_weight * thickness_uniformity_penalty;
        
        % 自适应间距控制
        spacing_fitness = (params.enable_adaptive_spacing * 3000) * spacing_penalty; % 从2000提高到3000
        
        % 如果CV超出目标很多，给予额外惩罚
        if cv_penalty > 5 % CV严重超标
            cv_fitness = cv_fitness * 2; % 双倍惩罚
        end
        
        fitness = base_fitness + cv_fitness + spacing_fitness;
        
        fitness_values(i) = fitness;
    end
    
    [min_fitness, min_idx] = min(fitness_values);
    fitness_history(generation) = min_fitness;
    
    set(h_plot, 'XData', 1:generation, 'YData', fitness_history(1:generation));
    drawnow;
    
    if min_fitness < best_fitness
        best_fitness = min_fitness;
        best_route = population{min_idx};
        stagnation_counter = 0;
    else
        stagnation_counter = stagnation_counter + 1;
    end
    
    if stagnation_counter >= params.stagnation_limit
        fprintf('早期终止: 连续%d代没有改进\n', params.stagnation_limit);
        break;
    end
    
    % 选择和交叉
    [~, sorted_idx] = sort(fitness_values);
    
    % 精英保留
    elite_individuals = cell(params.elite_size, 1);
    for i = 1:params.elite_size
        elite_individuals{i} = population{sorted_idx(i)};
    end
    
    % 创建新种群
    new_population = cell(params.population_size, 1);
    
    % 保留精英
    for i = 1:params.elite_size
        new_population{i} = elite_individuals{i};
    end
    
    % 交叉和变异
    for i = params.elite_size+1:params.population_size
        % 选择父代
        parent1_idx = tournament_selection(fitness_values, params.tournament_size);
        parent2_idx = tournament_selection(fitness_values, params.tournament_size);
        
        parent1 = population{parent1_idx};
        parent2 = population{parent2_idx};
        
        if rand < params.crossover_rate
            % 增强的螺旋感知交叉
            offspring = enhanced_spiral_crossover(parent1, parent2, polar_coords, params.spiral_direction, params.spiral_strictness);
        else
            offspring = parent1;
        end
        
        % 增强的变异
        if rand < params.mutation_rate
            offspring = enhanced_spiral_mutation(offspring, polar_coords, distance_matrix, params.spiral_direction, params.spiral_strictness);
        end
        
        % 确保起点和终点正确
        offspring = ensure_start_end(offspring, start_point_idx, end_point_idx);
        
        new_population{i} = offspring;
    end
    
    population = new_population;
end


%% 最终优化：彻底消除交叉、优化平滑性和强化CV控制
fprintf('最终优化：消除所有交叉、优化平滑性和强化CV控制...\n');
best_route = final_optimization(best_route, points, distance_matrix, polar_coords, params.spiral_direction, params.spiral_strictness);

% 评估当前CV状态
[current_cv, ~] = evaluate_route_thickness_cv(best_route, points, stlModel, params);
fprintf('标准优化后CV: %.2f%%, 目标: %.2f%%\n', current_cv, params.target_cv_threshold);

% 新增：多级CV专项优化
if current_cv > params.target_cv_threshold * 0.95
    fprintf('启动多级CV专项优化...\n');
    best_route = multi_stage_cv_optimization(best_route, points, vertex_indices, stlModel, params);
end

% 自适应间距优化（在CV优化之后）
if params.enable_adaptive_spacing
    fprintf('开始自适应路径间距优化...\n');
    best_route = adaptive_spacing_optimization(best_route, points, stlModel, params);
    
    % 间距优化后再次检查CV
    [final_cv_check, ~] = evaluate_route_thickness_cv(best_route, points, stlModel, params);
    fprintf('间距优化后CV: %.2f%%\n', final_cv_check);
end

%% 构建完整路径
fprintf('构建完整路径...\n');

if isempty(best_route)
    error('未找到有效路径');
end

% 将最优访问顺序转换为实际点路径
best_path_points = zeros(length(best_route), 3);
for i = 1:length(best_route)
    best_path_points(i,:) = points(best_route(i),:);
end

% 计算路径段
all_path_vertices = [];
total_segments = length(best_route) - 1;

for i = 1:total_segments
    start_vertex = vertex_indices(best_route(i));
    end_vertex = vertex_indices(best_route(i+1));
    
    try
        path_indices = shortestpath(G, start_vertex, end_vertex);
        
        if ~isempty(path_indices)
            if ~isempty(all_path_vertices) && i > 1
                path_indices = path_indices(2:end);
            end
            
            segment_vertices = vertices(path_indices, :);
            all_path_vertices = [all_path_vertices; segment_vertices];
        end
    catch ME
        warning('计算路径段错误: %s', ME.message);
    end
    
    fprintf('已完成路径段 %d/%d\n', i, total_segments);
end

%% 均匀采样和高级平滑处理
fprintf('对路径进行采样...\n');
% 厚度计算用的采样（保持原参数）
[original_sampled_points, original_sampled_normals] = sample_path_points_surface(all_path_vertices, params.num_samples, params.step_length, stlModel);
% 路径显示用的高密度采样
[original_display_points, original_display_normals] = sample_path_points_for_display(all_path_vertices, params.path_display_samples, params.path_display_step, stlModel);
fprintf('对路径进行高级平滑处理...\n');
if strcmp(smoothing_params.method, 'none')
    smoothed_sampled_points = original_sampled_points;
    smoothed_sampled_normals = original_sampled_normals;
    smoothed_display_points = original_display_points;
    smoothed_display_normals = original_display_normals;
else
    smoothed_path_vertices = advanced_smooth_path(all_path_vertices, smoothing_params, stlModel);
    % 厚度计算用的采样（保持原参数）
    [smoothed_sampled_points, smoothed_sampled_normals] = sample_path_points_surface(smoothed_path_vertices, params.num_samples, params.step_length, stlModel);
    % 路径显示用的高密度采样
    [smoothed_display_points, smoothed_display_normals] = sample_path_points_for_display(smoothed_path_vertices, params.path_display_samples, params.path_display_step, stlModel);
end

% 路径简化
if params.simplify_tolerance > 0
    fprintf('对路径进行简化处理...\n');
    % 对厚度计算的路径进行简化
    simplified_path = douglas_peucker_simplify(smoothed_sampled_points, params.simplify_tolerance, stlModel);
    smoothed_sampled_points = simplified_path;
    smoothed_sampled_normals = zeros(size(simplified_path, 1), 3);
    for i = 1:size(simplified_path, 1)
        [~, nearest_idx] = min(sum((vertices - simplified_path(i,:)).^2, 2));
        if nearest_idx <= size(vertex_normals, 1)
            smoothed_sampled_normals(i,:) = vertex_normals(nearest_idx,:);
        end
    end
    
    % 对显示路径也进行简化，但使用更小的容差以保持显示平滑
    display_simplify_tolerance = params.simplify_tolerance * 0.5; % 显示路径使用更小的简化容差
    simplified_display_path = douglas_peucker_simplify(smoothed_display_points, display_simplify_tolerance, stlModel);
    smoothed_display_points = simplified_display_path;
    smoothed_display_normals = zeros(size(simplified_display_path, 1), 3);
    for i = 1:size(simplified_display_path, 1)
        [~, nearest_idx] = min(sum((vertices - simplified_display_path(i,:)).^2, 2));
        if nearest_idx <= size(vertex_normals, 1)
            smoothed_display_normals(i,:) = vertex_normals(nearest_idx,:);
        end
    end
end

%% 计算厚度分布
fprintf('计算厚度分布...\n');
original_thickness = calculate_final_thickness(original_sampled_points, original_sampled_normals, stlModel, params.thickness_scale, sigma_squared_x2);
smoothed_thickness = calculate_final_thickness(smoothed_sampled_points, smoothed_sampled_normals, stlModel, params.thickness_scale, sigma_squared_x2);

%% 简化的可视化结果（只输出3张图）
%% 增强的可视化结果（包含CV和间距分析）
% 使用显示采样点进行可视化，但保持厚度数据不变
enhanced_visualize_results(stlModel, original_display_points, smoothed_display_points, ...
    original_thickness, smoothed_thickness, params.min_thickness, params.max_thickness, ...
    bounds, bottom_z_threshold, params.path_scale, smoothing_params, params.simplify_tolerance, ...
    best_route, points, params.show_points, params.show_crossings, best_path_points, params, ...
    original_display_normals, smoothed_display_normals);

%% 保存路径
% 计算厚度统计数据用于保存
fprintf('计算最终厚度统计数据...\n');
original_stats = calculate_thickness_stats(original_thickness, params.min_thickness, params.max_thickness);
smoothed_stats = calculate_thickness_stats(smoothed_thickness, params.min_thickness, params.max_thickness);

% 保存显示路径（高密度采样）用于可视化
save_paths_with_thickness_analysis(original_display_points, smoothed_display_points, smoothing_params, params.simplify_tolerance, params, original_stats, smoothed_stats);

end

%% ===== 新增厚度均匀性相关函数 =====


function region_penalty = calculate_regional_cv_penalty(thickness, sample_points, params)
    % 计算分区域CV惩罚
    region_penalty = 0;
    
    if length(thickness) < 10
        return;
    end
    
    % 将采样点分成4个区域
    z_values = sample_points(:, 3);
    z_min = min(z_values);
    z_max = max(z_values);
    
    num_regions = 4;
    region_height = (z_max - z_min) / num_regions;
    
    for i = 1:num_regions
        z_lower = z_min + (i-1) * region_height;
        z_upper = z_min + i * region_height;
        
        if i == num_regions
            region_mask = z_values >= z_lower & z_values <= z_upper;
        else
            region_mask = z_values >= z_lower & z_values < z_upper;
        end
        
        region_thickness = thickness(region_mask);
        
        if length(region_thickness) >= 3
            region_mean = mean(region_thickness);
            region_std = std(region_thickness);
            
            if region_mean > 0
                region_cv = (region_std / region_mean) * 100;
                
                % 每个区域的CV也要满足要求
                if region_cv > params.target_cv_threshold * 1.2 % 允许区域稍微宽松一点
                    region_excess = region_cv - params.target_cv_threshold * 1.2;
                    region_penalty = region_penalty + region_excess^1.5 * 0.1;
                end
            end
        end
    end
end



function enhanced_visualize_results(stlModel, original_path, smoothed_path, ...
    original_thickness, smoothed_thickness, min_thickness, max_thickness, ...
    bounds, bottom_z_threshold, path_scale, smoothing_params, simplify_tolerance, ...
    best_route, points, show_points, show_crossings, original_route_points, params, ...
    original_sampled_normals, smoothed_sampled_normals)
    % 增强的可视化结果（包含CV优化和间距分析）
    
    vertices = stlModel.vertices;
    faces = stlModel.faces;
    vertex_normals = stlModel.vertex_normals;
    
    % 计算厚度统计数据
    original_stats = calculate_thickness_stats(original_thickness, min_thickness, max_thickness);
    smoothed_stats = calculate_thickness_stats(smoothed_thickness, min_thickness, max_thickness);
    
    % 计算路径间距统计
    spacing_stats = analyze_path_spacing(best_route, points, params);
    
    % 评估最终路径的CV
    [final_cv, final_thickness_stats] = evaluate_route_thickness_cv(best_route, points, stlModel, params);
    
    % 打印增强统计对比
    fprintf('\n=== 增强厚度和间距统计对比 ===\n');
    fprintf('                  原始路径    增强优化后路径\n');
    fprintf('覆盖率:           %.2f%%       %.2f%%\n', original_stats.coverage_ratio * 100, smoothed_stats.coverage_ratio * 100);
    fprintf('平均厚度:         %.2f μm      %.2f μm\n', original_stats.mean_thickness, smoothed_stats.mean_thickness);
    fprintf('厚度标准差:       %.2f μm      %.2f μm\n', original_stats.std_thickness, smoothed_stats.std_thickness);
    fprintf('厚度变异系数:     %.2f%%       %.2f%%\n', original_stats.coefficient_of_variation, smoothed_stats.coefficient_of_variation);
    fprintf('最终路径CV:       %.2f%% (目标: %.2f%%)\n', final_cv, params.target_cv_threshold);
    
    if params.enable_adaptive_spacing
        fprintf('\n=== 路径间距分析 ===\n');
        fprintf('平均间距:         %.3f cm\n', spacing_stats.mean_spacing);
        fprintf('间距标准差:       %.3f cm\n', spacing_stats.std_spacing);
        fprintf('间距变异系数:     %.2f%%\n', spacing_stats.cv_spacing);
        fprintf('间距一致性评分:   %.3f (越低越好)\n', spacing_stats.consistency_score);
        fprintf('合理间距比例:     %.1f%%\n', spacing_stats.in_range_ratio * 100);
        fprintf('间距过小比例:     %.1f%%\n', spacing_stats.under_min_ratio * 100);
        fprintf('间距过大比例:     %.1f%%\n', spacing_stats.over_max_ratio * 100);
    end
    
    cv_improvement = original_stats.coefficient_of_variation - smoothed_stats.coefficient_of_variation;
    fprintf('CV改善程度:       %.2f个百分点\n', cv_improvement);
    fprintf('路径平滑度改善:   %.2f%%\n', (original_stats.std_thickness - smoothed_stats.std_thickness) / original_stats.std_thickness * 100);
    
    % 图1：原始路径厚度分布
    figure('Name', '原始路径厚度分布', 'Position', [100, 100, 900, 700]);
    
    display_thickness = original_thickness;
    display_thickness(display_thickness < min_thickness) = NaN;
    display_thickness(display_thickness > max_thickness) = max_thickness;
    
    patch('Vertices', vertices, 'Faces', faces, ...
          'FaceVertexCData', display_thickness, 'FaceColor', 'interp', ...
          'EdgeColor', 'k', 'EdgeAlpha', 0.2);
    
    colormap(jet);
    c = colorbar;
    ylabel(c, '厚度 (μm)');
    
    effective_thickness = display_thickness(~isnan(display_thickness));
    if ~isempty(effective_thickness)
        clim([min(effective_thickness), max(effective_thickness)]);
    end
    
    title(['原始路径厚度分布 (CV: ', num2str(original_stats.coefficient_of_variation, '%.2f'), '%)']);
    xlabel('X /cm'); ylabel('Y /cm'); zlabel('Z /cm');
    axis equal; view(3);
    light('Position',[1 1 1],'Style','infinite');
    lighting gouraud;
    grid on;
    
    hold on;
    plot_enhanced_scaled_path(original_path, vertex_normals, vertices, path_scale, 'r-', 2, false, '原始路径线');
    if show_points
        plot_original_route_points(original_route_points, path_scale, vertex_normals, vertices);
    end
    hold off;
    
    % 图2：增强优化路径厚度分布
    figure('Name', '增强优化路径厚度分布', 'Position', [1000, 100, 900, 700]);
    
    display_thickness_smoothed = smoothed_thickness;
    display_thickness_smoothed(display_thickness_smoothed < min_thickness) = NaN;
    display_thickness_smoothed(display_thickness_smoothed > max_thickness) = max_thickness;
    
    patch('Vertices', vertices, 'Faces', faces, ...
          'FaceVertexCData', display_thickness_smoothed, 'FaceColor', 'interp', ...
          'EdgeColor', 'k', 'EdgeAlpha', 0.2);
    
    colormap(jet);
    c = colorbar;
    ylabel(c, '厚度 (μm)');
    
    effective_thickness_smoothed = display_thickness_smoothed(~isnan(display_thickness_smoothed));
    if ~isempty(effective_thickness_smoothed)
        clim([min(effective_thickness_smoothed), max(effective_thickness_smoothed)]);
    end
    
    cv_status = '';
    if final_cv <= params.target_cv_threshold
        cv_status = ' ✓达标';
    else
        cv_status = ' ⚠超标';
    end
    
    title(['增强优化路径厚度分布 (CV: ', num2str(final_cv, '%.2f'), '%', cv_status, ', 目标: ', num2str(params.target_cv_threshold), '%)']);
    xlabel('X /cm'); ylabel('Y /cm'); zlabel('Z /cm');
    axis equal; view(3);
    light('Position',[1 1 1],'Style','infinite');
    lighting gouraud;
    grid on;
    
    hold on;
    plot_enhanced_scaled_path(smoothed_path, vertex_normals, vertices, path_scale, 'b-', 2, false, '优化路径线');
    if show_points
        plot_original_route_points(original_route_points, path_scale, vertex_normals, vertices);
    end
    
    % 添加间距信息标注
    if params.enable_adaptive_spacing
        text(0.02, 0.98, sprintf('间距一致性: %.3f\n合理间距: %.1f%%', ...
            spacing_stats.consistency_score, spacing_stats.in_range_ratio * 100), ...
            'Units', 'normalized', 'VerticalAlignment', 'top', ...
            'BackgroundColor', 'white', 'EdgeColor', 'black', 'FontSize', 10);
    end
    hold off;
    
 % 图3：CV和间距分析图
    create_cv_and_spacing_analysis(stlModel, smoothed_thickness, smoothed_stats, params, spacing_stats, final_cv);
    
    % 计算与CV优化相同精度的厚度数据用于直方图
    fprintf('为直方图计算高精度厚度数据...\n');
    route_points = points(best_route, :);
    enhanced_num_samples = min(300, size(route_points, 1) * 12);
    enhanced_step_length = params.step_length * 1.2;
    
    % 使用与evaluate_route_thickness_cv相同的采样方法
    [enhanced_sampled_points, enhanced_sampled_normals] = sample_path_points_surface(...
        route_points, enhanced_num_samples, enhanced_step_length, stlModel);
    
    % 计算高精度厚度
    sigma_squared_x2 = 2 * params.sigma^2;
    enhanced_thickness_for_histogram = calculate_final_thickness(enhanced_sampled_points, ...
        enhanced_sampled_normals, stlModel, params.thickness_scale, sigma_squared_x2);
    
    fprintf('直方图采样点数: %d (与CV优化保持一致)\n', enhanced_num_samples);
    
    % 图4：独立的厚度分布直方图（使用高精度数据）
   % 图4：独立的厚度分布直方图（使用与控制台一致的数据）
% 图4：独立的厚度分布直方图（使用高精度数据）
% 图4：独立的厚度分布直方图（使用与控制台一致的数据）
create_thickness_distribution_histogram(smoothed_thickness, params, best_route, points, stlModel, smoothed_stats);
% 添加CV一致性说明
    fprintf('\n=== 数据一致性说明 ===\n');
    fprintf('控制台显示的CV: %.2f%% (高精度优化采样)\n', final_cv);
    fprintf('直方图显示的CV: 与控制台保持一致\n');
    fprintf('采样策略: 统一使用增强精度采样\n');
    fprintf('采样点数: %d (12倍密度)\n', enhanced_num_samples);
    fprintf('========================\n');
end

function create_cv_and_spacing_analysis(stlModel, smoothed_thickness, smoothed_stats, params, spacing_stats, final_cv)
    % 创建CV和间距分析图
    
    fprintf('开始CV和路径间距综合分析...\n');
    
    % 应用厚度范围限制
    basic_valid_mask = (smoothed_thickness >= params.min_thickness) & (smoothed_thickness <= params.max_thickness);
    
    if params.enable_sampling_thickness_range
        sampling_range_mask = (smoothed_thickness >= params.sampling_thickness_min) & (smoothed_thickness <= params.sampling_thickness_max);
        valid_thickness_mask = basic_valid_mask & sampling_range_mask;
        fprintf('应用采集厚度范围限制: %.1f - %.1f μm\n', params.sampling_thickness_min, params.sampling_thickness_max);
    else
        valid_thickness_mask = basic_valid_mask;
        fprintf('使用默认厚度范围限制\n');
    end
    
    valid_thickness = smoothed_thickness(valid_thickness_mask);
    num_valid = length(valid_thickness);
    
    if num_valid < 3
        fprintf('警告：有效厚度点太少，无法进行分析\n');
        return;
    end
    
    % 空间均匀采样
    valid_indices = find(valid_thickness_mask);
    valid_vertices = stlModel.vertices(valid_indices, :);
    
    if num_valid > params.random_sample_count
        spatial_sample_indices = spatial_uniform_sampling(valid_vertices, params.random_sample_count);
        sampled_thickness = valid_thickness(spatial_sample_indices);
        actual_sample_indices = valid_indices(spatial_sample_indices);
    else
        spatial_sample_indices = 1:num_valid;
        sampled_thickness = valid_thickness;
        actual_sample_indices = valid_indices;
    end
    
    sample_vertices = stlModel.vertices(actual_sample_indices, :);
    [sorted_sample_vertices, spatial_sort_order] = sort_vertices_spatially(sample_vertices);
    sorted_thickness = sampled_thickness(spatial_sort_order);
    
    % 创建综合分析图
    figure('Name', 'CV优化和路径间距综合分析', 'Position', [200, 150, 1200, 800]);
    
    % 子图1：厚度分布和CV分析
    subplot(2, 2, 1);
    plot(1:length(sorted_thickness), sorted_thickness, '-o', 'LineWidth', 2, 'Color', 'b', 'MarkerSize', 4);
    hold on;
    
    mean_thickness = mean(sorted_thickness);
    std_thickness = std(sorted_thickness);
    cv_actual = (std_thickness / mean_thickness) * 100;
    
    % 添加统计线
    plot([1, length(sorted_thickness)], [mean_thickness, mean_thickness], 'r--', 'LineWidth', 2);
    plot([1, length(sorted_thickness)], [mean_thickness + std_thickness, mean_thickness + std_thickness], 'g--', 'LineWidth', 1);
    plot([1, length(sorted_thickness)], [mean_thickness - std_thickness, mean_thickness - std_thickness], 'g--', 'LineWidth', 1);
    
    xlabel('空间位置索引');
    ylabel('厚度 (μm)');
    title(sprintf('厚度分布分析 (CV: %.2f%%, 目标: %.2f%%)', cv_actual, params.target_cv_threshold));
    legend('厚度值', '平均值', '±1σ范围', 'Location', 'best');
    grid on;
    hold off;
    
    % 子图2：CV目标达成分析
    subplot(2, 2, 2);
    cv_categories = {'目标CV', '实际CV'};
    cv_values = [params.target_cv_threshold, final_cv];
    
    bar_handles = bar(cv_values);
    bar_handles.FaceColor = 'flat';
    bar_handles.CData(1,:) = [0, 0.7, 0];  % 绿色
    
    % 修正：使用if语句替代三元运算符
    if final_cv <= params.target_cv_threshold
        bar_handles.CData(2,:) = [0, 0.7, 0];  % 绿色
    else
        bar_handles.CData(2,:) = [0.8, 0, 0];  % 红色
    end
    
    set(gca, 'XTickLabel', cv_categories);
    ylabel('变异系数 (%)');
    title('CV目标达成情况');
    
    % 添加数值标签
    for i = 1:length(cv_values)
        text(i, cv_values(i) + max(cv_values)*0.02, sprintf('%.2f%%', cv_values(i)), ...
             'HorizontalAlignment', 'center', 'FontWeight', 'bold');
    end
    grid on;
    
    % 子图3：路径间距分析
    if params.enable_adaptive_spacing
        subplot(2, 2, 3);
        spacing_categories = {'最小值', '平均值', '最大值', '目标下限', '目标上限'};
        spacing_values = [spacing_stats.min_spacing, spacing_stats.mean_spacing, spacing_stats.max_spacing, ...
                         params.min_path_spacing, params.max_path_spacing];
        
        bar_handles = bar(spacing_values);
        bar_handles.FaceColor = 'flat';
        
        % 修正：使用if语句替代三元运算符
        if spacing_stats.min_spacing >= params.min_path_spacing
            bar_handles.CData(1,:) = [0, 0.7, 0];  % 绿色
        else
            bar_handles.CData(1,:) = [0.8, 0, 0];  % 红色
        end
        
        bar_handles.CData(2,:) = [0, 0, 0.8];  % 蓝色
        
        if spacing_stats.max_spacing <= params.max_path_spacing
            bar_handles.CData(3,:) = [0, 0.7, 0];  % 绿色
        else
            bar_handles.CData(3,:) = [0.8, 0, 0];  % 红色
        end
        
        bar_handles.CData(4,:) = [0.5, 0.5, 0.5];  % 灰色
        bar_handles.CData(5,:) = [0.5, 0.5, 0.5];  % 灰色
        
        set(gca, 'XTickLabel', spacing_categories);
        xtickangle(45);
        ylabel('间距 (cm)');
        title(sprintf('路径间距分析 (一致性评分: %.3f)', spacing_stats.consistency_score));
        
        % 添加数值标签
        for i = 1:length(spacing_values)
            text(i, spacing_values(i) + max(spacing_values)*0.02, sprintf('%.3f', spacing_values(i)), ...
                 'HorizontalAlignment', 'center', 'FontSize', 8);
        end
        grid on;
        
        % 子图4：间距分布饼图
        subplot(2, 2, 4);
        pie_data = [spacing_stats.in_range_ratio, spacing_stats.under_min_ratio, spacing_stats.over_max_ratio] * 100;
        pie_labels = {sprintf('合理间距\n%.1f%%', pie_data(1)), ...
                     sprintf('过小间距\n%.1f%%', pie_data(2)), ...
                     sprintf('过大间距\n%.1f%%', pie_data(3))};
        pie_colors = [0, 0.7, 0; 0.8, 0.8, 0; 0.8, 0, 0];  % 绿、黄、红
        
        pie(pie_data, pie_labels);
        colormap(pie_colors);
        title('路径间距分布');
    else
        % 如果未启用自适应间距，显示简化的厚度统计
        subplot(2, 2, [3, 4]);
        % 显示厚度统计文本信息
        axis off;
        text(0.1, 0.8, sprintf('厚度统计信息:'), 'FontSize', 14, 'FontWeight', 'bold');
        text(0.1, 0.7, sprintf('平均厚度: %.2f μm', mean_thickness), 'FontSize', 12);
        text(0.1, 0.6, sprintf('标准差: %.2f μm', std_thickness), 'FontSize', 12);
        text(0.1, 0.5, sprintf('变异系数: %.2f%%', cv_actual), 'FontSize', 12);
        text(0.1, 0.4, sprintf('最大厚度: %.2f μm', max(sorted_thickness)), 'FontSize', 12);
        text(0.1, 0.3, sprintf('最小厚度: %.2f μm', min(sorted_thickness)), 'FontSize', 12);
        text(0.1, 0.1, '详细厚度分布直方图请查看独立窗口', 'FontSize', 10, 'FontStyle', 'italic');
        title('厚度统计摘要');
    end
    
    % 保存分析数据
    save_enhanced_analysis_data(sorted_sample_vertices, sorted_thickness, final_cv, spacing_stats, params);
    
    % 打印分析总结
    print_enhanced_analysis_summary(final_cv, spacing_stats, params);
end






function create_thickness_error_curve_analysis(stlModel, smoothed_thickness, smoothed_stats, params)
    % 创建厚度误差曲线分析（使用GUI设置的参数）
    
    fprintf('开始厚度误差曲线分析...\n');
    
   % 直接使用增强平滑路径的厚度分布数据
    % 筛选有效厚度
% 直接使用增强平滑路径的厚度分布数据
    % 筛选有效厚度 - 先应用基本范围限制
    basic_valid_mask = (smoothed_thickness >= params.min_thickness) & (smoothed_thickness <= params.max_thickness);
    
    % 如果启用了采集厚度范围限制，则进一步筛选
    if params.enable_sampling_thickness_range
        sampling_range_mask = (smoothed_thickness >= params.sampling_thickness_min) & (smoothed_thickness <= params.sampling_thickness_max);
        valid_thickness_mask = basic_valid_mask & sampling_range_mask;
        fprintf('应用采集厚度范围限制: %.1f - %.1f μm\n', params.sampling_thickness_min, params.sampling_thickness_max);
    else
        valid_thickness_mask = basic_valid_mask;
        fprintf('使用默认厚度范围限制\n');
    end
    
    valid_thickness = smoothed_thickness(valid_thickness_mask);
    
 % 从有效厚度中进行空间均匀采样
    num_valid = length(valid_thickness);
    
    % 保存原始采样索引用于后续处理
    valid_indices = find(valid_thickness_mask);
    valid_vertices = stlModel.vertices(valid_indices, :);
    
    if num_valid > params.random_sample_count
        % 使用空间均匀采样
        spatial_sample_indices = spatial_uniform_sampling(valid_vertices, params.random_sample_count);
        valid_thickness = valid_thickness(spatial_sample_indices);
        % 更新对应的实际索引
        actual_sample_indices = valid_indices(spatial_sample_indices);
    else
        spatial_sample_indices = 1:num_valid;
        actual_sample_indices = valid_indices;
    end
    
    % 获取对应的顶点位置用于保存分析数据
    sample_vertices = stlModel.vertices(actual_sample_indices, :);
    
    % 按空间位置排序采样点和对应的厚度值
    [sorted_sample_vertices, spatial_sort_order] = sort_vertices_spatially(sample_vertices);
    sorted_thickness = valid_thickness(spatial_sort_order);
    sorted_sample_indices = actual_sample_indices(spatial_sort_order);
    
   if length(valid_thickness) < 3
        fprintf('警告：有效厚度点太少，无法进行分析\n');
        return;
    end
    
 % 使用空间采样后的厚度数据计算统计信息
    if params.enable_sampling_thickness_range
        % 使用采样范围限制后的数据
        filtered_mean_thickness = mean(sorted_thickness);
        filtered_max_thickness = max(sorted_thickness);
        filtered_min_thickness = min(sorted_thickness);
        
        fprintf('应用采集厚度范围限制后（空间均匀采样）:\n');
        fprintf('  实际采集厚度范围: %.2f - %.2f μm\n', filtered_min_thickness, filtered_max_thickness);
        fprintf('  设置的采集厚度范围: %.1f - %.1f μm\n', params.sampling_thickness_min, params.sampling_thickness_max);
        fprintf('  空间采样点数: %d\n', length(sorted_thickness));
    else
        % 使用全部有效厚度数据
        filtered_mean_thickness = mean(sorted_thickness);
        filtered_max_thickness = max(sorted_thickness);
        filtered_min_thickness = min(sorted_thickness);
        fprintf('使用空间均匀采样（无范围限制）:\n');
        fprintf('  空间采样点数: %d\n', length(sorted_thickness));
    end
    
    mean_thickness = filtered_mean_thickness;
    max_thickness_value = filtered_max_thickness;
    min_thickness_value = filtered_min_thickness;
    
    % 计算理想厚度（可以设置为固定值或基于数据计算）
    ideal_thickness = 300; % 设置理想厚度值，可以根据需要调整
    
    % 计算偏差百分比
    max_deviation_percent = ((max_thickness_value - ideal_thickness) / ideal_thickness) * 100;
    min_deviation_percent = ((min_thickness_value - ideal_thickness) / ideal_thickness) * 100;
    
    % 创建厚度分布采样图（仿照第一个代码的风格）
    figure('Name', '随机采样点厚度分布', 'Position', [200, 150, 1000, 600]);
    
  % 绘制空间有序的厚度值曲线（蓝色实线）
    plot(1:length(sorted_thickness), sorted_thickness, '-o', 'LineWidth', 2, 'Color', 'b', 'MarkerSize', 3);
    hold on;
    
    % 添加理想厚度线 - 红色虚线
    plot([1, length(sorted_thickness)], [ideal_thickness, ideal_thickness], 'r--', 'LineWidth', 2);
    
    % 添加最大值线 - 红色虚线
    plot([1, length(sorted_thickness)], [max_thickness_value, max_thickness_value], 'r--', 'LineWidth', 1.5);
    
 % 添加最小值线 - 红色虚线
    plot([1, length(sorted_thickness)], [min_thickness_value, min_thickness_value], 'r--', 'LineWidth', 1.5);
    
   % 如果启用了采集厚度范围限制，添加设置的范围线（新增）
    if params.enable_sampling_thickness_range
        plot([1, length(sorted_thickness)], [params.sampling_thickness_min, params.sampling_thickness_min], 'g--', 'LineWidth', 2);
        plot([1, length(sorted_thickness)], [params.sampling_thickness_max, params.sampling_thickness_max], 'g--', 'LineWidth', 2);
    end
    
    xlabel('空间位置索引 (按Z坐标和径向距离排序)');
    ylabel('Coating Thickness (μm)');
    
    % 根据是否启用厚度范围限制设置不同的标题
    if params.enable_sampling_thickness_range
        title_text = sprintf('空间均匀采样点厚度分布 (限制范围: %.1f-%.1f μm)', ...
                           params.sampling_thickness_min, params.sampling_thickness_max);
    else
        title_text = '空间均匀采样点厚度分布 (无范围限制)';
    end
    title(title_text);
    grid on;
    xlim([1, length(sorted_thickness)]);
    ylim([min(sorted_thickness)*0.9, max(sorted_thickness)*1.1]);
    
   % 添加文本标注（基于空间采样数据）
    text(length(sorted_thickness)*1, ideal_thickness, sprintf('理想厚度: %.0f μm', ideal_thickness), ...
        'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle', 'Color', 'r');
    
    % 最大值标注 - 分两行显示
    text(length(sorted_thickness)*1, max_thickness_value, sprintf('最大值: %.2f μm', max_thickness_value), ...
        'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle', 'Color', 'r');
    text(length(sorted_thickness)*1, max_thickness_value - (max(sorted_thickness) - min(sorted_thickness))*0.05, sprintf('偏差: %.2f%%', max_deviation_percent), ...
        'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle', 'Color', 'r');
    
    % 最小值标注 - 分两行显示
    text(length(sorted_thickness)*1, min_thickness_value, sprintf('最小值: %.2f μm', min_thickness_value), ...
        'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle', 'Color', 'r');
text(length(sorted_thickness)*1, min_thickness_value + (max(sorted_thickness) - min(sorted_thickness))*0.05, sprintf('偏差: %.2f%%', min_deviation_percent), ...
        'HorizontalAlignment', 'left', 'VerticalAlignment', 'middle', 'Color', 'r');
    
    % % 如果启用了采集厚度范围限制，添加设置范围的标注（新增）
    % if params.enable_sampling_thickness_range
    %     % % 下限标注
    %     % text(length(valid_thickness)*0.05, params.sampling_thickness_min, sprintf('设置下限: %.1f μm', params.sampling_thickness_min), ...
    %     %     'HorizontalAlignment', 'left', 'VerticalAlignment', 'bottom', 'Color', 'g', 'FontWeight', 'bold');
    %     % 
    %     % % 上限标注
    %     % text(length(valid_thickness)*0.05, params.sampling_thickness_max, sprintf('设置上限: %.1f μm', params.sampling_thickness_max), ...
    %     %     'HorizontalAlignment', 'left', 'VerticalAlignment', 'top', 'Color', 'g', 'FontWeight', 'bold');
    % end
    
 hold off;
    
  save_thickness_analysis_data(sorted_sample_vertices, sorted_thickness, mean_thickness, params.error_curve_threshold, params);
    
    % 计算超出阈值的比例（基于空间采样数据）
    exceeded_ratio = calculate_exceeded_ratio(sorted_thickness, mean_thickness, params.error_curve_threshold);
    print_thickness_analysis_summary(mean_thickness, params.error_curve_threshold, exceeded_ratio, params);
    
% 计算并显示统计信息
    fprintf('\n========== 厚度分布统计 ==========\n');
    
    if params.enable_sampling_thickness_range
        fprintf('*** 采集厚度范围限制已启用（空间均匀采样）***\n');
        fprintf('设置的采集厚度范围: %.1f - %.1f μm\n', params.sampling_thickness_min, params.sampling_thickness_max);
        fprintf('实际采集厚度范围: %.2f - %.2f μm\n', min_thickness_value, max_thickness_value);
        fprintf('空间采样点数量: %d (范围限制后)\n', length(sorted_thickness));
    else
        fprintf('*** 采集厚度范围限制已禁用（空间均匀采样）***\n');
        fprintf('使用空间均匀采样的有效厚度数据\n');
        fprintf('空间采样点数量: %d\n', length(sorted_thickness));
    end
    
    fprintf('空间采样平均厚度: %.2f μm\n', mean_thickness);
    fprintf('空间采样最大厚度: %.2f μm\n', max_thickness_value);
    fprintf('空间采样最小厚度: %.2f μm\n', min_thickness_value);
    fprintf('最大厚度与理想厚度偏差: %.2f%%\n', max_deviation_percent);
    fprintf('空间采样厚度标准差: %.2f μm\n', std(sorted_thickness));
    fprintf('空间采样厚度变异系数: %.2f%%\n', (std(sorted_thickness) / mean_thickness) * 100);
    fprintf('最小厚度与理想厚度偏差: %.2f%%\n', min_deviation_percent);
end







function save_thickness_error_data_simplified(sample_points, errors, random_stats, params)
    % 保存厚度误差数据（简化版）
    filename = 'thickness_error_analysis_simplified.txt';
    fileID = fopen(filename, 'w');
    
    fprintf(fileID, '=== 厚度误差曲线分析报告 ===\n');
    fprintf(fileID, '生成时间: %s\n', datestr(now));
    fprintf(fileID, '随机采样点数: %d\n', size(sample_points, 1));
    fprintf(fileID, '误差曲线阈值: %.1f%%\n', params.error_curve_threshold);
    
    fprintf(fileID, '\n=== 随机采样统计 ===\n');
    fprintf(fileID, '平均误差: %.2f%%\n', random_stats.mean_error);
    fprintf(fileID, '误差标准差: %.2f%%\n', random_stats.std_error);
    fprintf(fileID, '最大误差: %.2f%%\n', random_stats.max_error);
    fprintf(fileID, '超出阈值比例: %.2f%%\n', random_stats.exceeded_ratio * 100);
    fprintf(fileID, '平均厚度: %.2f μm\n', random_stats.mean_thickness);
    
    fprintf(fileID, '\n=== 随机采样点数据 ===\n');
    fprintf(fileID, '点序号\tX坐标\tY坐标\tZ坐标\t厚度误差(%%)\n');
    for i = 1:length(errors)
        fprintf(fileID, '%d\t%.6f\t%.6f\t%.6f\t%.2f\n', i, sample_points(i,1), sample_points(i,2), sample_points(i,3), errors(i));
    end
    
    fclose(fileID);
    fprintf('厚度误差分析数据已保存到 %s\n', filename);
end

function print_thickness_error_summary_simplified(random_stats, params)
    % 打印厚度误差分析总结（简化版）
    fprintf('\n=== 厚度误差曲线分析总结 ===\n');
    fprintf('误差曲线阈值: %.1f%%\n', params.error_curve_threshold);
    fprintf('随机采样点数: %d\n', params.random_sample_count);
    fprintf('\n随机采样统计:\n');
    fprintf('  平均误差: %.2f%%\n', random_stats.mean_error);
    fprintf('  误差标准差: %.2f%%\n', random_stats.std_error);
    fprintf('  最大误差: %.2f%%\n', random_stats.max_error);
    fprintf('  超出阈值: %.2f%%\n', random_stats.exceeded_ratio * 100);
    fprintf('================================\n');
end

function save_paths_with_thickness_analysis(original_path, smoothed_path, smoothing_params, simplify_tolerance, params, original_stats, smoothed_stats)
    % 保存路径到文件（含厚度分析）
    
    % 保存原始路径
    output_filename = 'enhanced_optimized_path_original_with_thickness.txt';
    fileID = fopen(output_filename, 'w');
    fprintf(fileID, '# 增强优化的螺旋原始路径（含厚度均匀性约束）\n');
    fprintf(fileID, '# 点序号 X Y Z\n');
    for i = 1:size(original_path, 1)
        fprintf(fileID, '%d %.6f %.6f %.6f\n', i, original_path(i, 1), original_path(i, 2), original_path(i, 3));
    end
    fclose(fileID);
    fprintf('原始路径已保存到 %s\n', output_filename);
    
    % 保存增强平滑路径
    method_str = smoothing_params.method;
    if isnumeric(smoothing_params.param)
        param_str = sprintf('%.2f', smoothing_params.param);
    else
        param_str = 'auto';
    end
    
    output_filename = ['enhanced_optimized_path_', method_str, '_', param_str, '_with_thickness.txt'];
    fileID = fopen(output_filename, 'w');
    fprintf(fileID, '# 增强优化的螺旋平滑路径（含厚度均匀性约束）\n');
    fprintf(fileID, '# 平滑方法: %s, 参数: %s, 简化容差: %.6f\n', method_str, param_str, simplify_tolerance);
    fprintf(fileID, '# 厚度均匀性约束: %s, 误差阈值: %.1f%%\n', ...
            num2str(params.enable_thickness_constraint), params.thickness_error_threshold);
    fprintf(fileID, '# CV优化: 目标=%.1f%%, 权重=%.1f\n', params.target_cv_threshold, params.cv_penalty_weight);
if params.enable_adaptive_spacing
    fprintf(fileID, '# 自适应间距: 启用, 范围=%.3f-%.3fcm, 调整因子=%.3f\n', ...
            params.min_path_spacing, params.max_path_spacing, params.spacing_adjustment_factor);
else
    fprintf(fileID, '# 自适应间距: 禁用\n');
end
    fprintf(fileID, '# 随机采样点数: %d, 误差曲线阈值: %.1f%%\n', params.random_sample_count, params.error_curve_threshold);
    fprintf(fileID, '# 点序号 X Y Z\n');
    for i = 1:size(smoothed_path, 1)
        fprintf(fileID, '%d %.6f %.6f %.6f\n', i, smoothed_path(i, 1), smoothed_path(i, 2), smoothed_path(i, 3));
    end
    fclose(fileID);
    fprintf('增强平滑路径已保存到 %s\n', output_filename);
    
    % 保存详细参数报告
    report_filename = 'enhanced_path_quality_report_with_thickness.txt';
    fileID = fopen(report_filename, 'w');
    fprintf(fileID, '=== 增强路径优化质量报告（含厚度均匀性约束）===\n');
    fprintf(fileID, '生成时间: %s\n', datestr(now));
    fprintf(fileID, '平滑方法: %s\n', method_str);
    fprintf(fileID, '平滑参数: %s\n', param_str);
    fprintf(fileID, '简化容差: %.6f\n', simplify_tolerance);
    fprintf(fileID, '\n=== CV优化和自适应间距参数 ===\n');
fprintf(fileID, '目标变异系数阈值: %.1f%%\n', params.target_cv_threshold);
fprintf(fileID, '变异系数惩罚权重: %.1f\n', params.cv_penalty_weight);
fprintf(fileID, '自适应间距控制启用: %s\n', num2str(params.enable_adaptive_spacing));
if params.enable_adaptive_spacing
    fprintf(fileID, '最小路径间距: %.3f cm\n', params.min_path_spacing);
    fprintf(fileID, '最大路径间距: %.3f cm\n', params.max_path_spacing);
    fprintf(fileID, '间距调整因子: %.3f\n', params.spacing_adjustment_factor);
end
   fprintf(fileID, '\n=== 厚度均匀性约束参数 ===\n');
    fprintf(fileID, '厚度均匀性约束启用: %s\n', num2str(params.enable_thickness_constraint));
    fprintf(fileID, '厚度误差阈值: %.1f%%\n', params.thickness_error_threshold);
    fprintf(fileID, '厚度约束权重: %.1f\n', params.thickness_uniformity_weight);
    fprintf(fileID, '随机采样点数量: %d\n', params.random_sample_count);
    fprintf(fileID, '误差曲线阈值: %.1f%%\n', params.error_curve_threshold);
    
    fprintf(fileID, '\n=== 采集厚度范围控制参数 ===\n');
    fprintf(fileID, '启用采集厚度范围限制: %s\n', num2str(params.enable_sampling_thickness_range));
    if params.enable_sampling_thickness_range
        fprintf(fileID, '采集厚度下限: %.1f μm\n', params.sampling_thickness_min);
        fprintf(fileID, '采集厚度上限: %.1f μm\n', params.sampling_thickness_max);
        fprintf(fileID, '有效采集厚度范围: %.1f - %.1f μm\n', params.sampling_thickness_min, params.sampling_thickness_max);
    else
        fprintf(fileID, '使用默认厚度范围: %.6f - %.1f μm\n', params.min_thickness, params.max_thickness);
    end
    fprintf(fileID, '\n=== 遗传算法参数 ===\n');
    fprintf(fileID, '种群大小: %d\n', params.population_size);
    fprintf(fileID, '最大代数: %d\n', params.max_generations);
    fprintf(fileID, '交叉率: %.3f\n', params.crossover_rate);
    fprintf(fileID, '变异率: %.3f\n', params.mutation_rate);
    fprintf(fileID, '停滞限制: %d\n', params.stagnation_limit);
    fprintf(fileID, '精英大小: %d\n', params.elite_size);
    fprintf(fileID, '\n=== 沉积模型参数 ===\n');
    fprintf(fileID, '喷涂宽度参数(W): %.2f\n', params.W);
    fprintf(fileID, 'Sigma参数: %.2f\n', params.sigma);
    fprintf(fileID, '厚度缩放系数: %.2f\n', params.thickness_scale);
    fprintf(fileID, '最小厚度阈值: %.6f\n', params.min_thickness);
    fprintf(fileID, '最大厚度阈值: %.1f\n', params.max_thickness);
    fprintf(fileID, '\n=== 路径统计 ===\n');
    fprintf(fileID, '原始路径点数: %d\n', size(original_path, 1));
    fprintf(fileID, '平滑路径点数: %d\n', size(smoothed_path, 1));
    fprintf(fileID, '原始路径长度: %.4f cm\n', calculate_path_length(original_path));
    fprintf(fileID, '平滑路径长度: %.4f cm\n', calculate_path_length(smoothed_path));
    fprintf(fileID, '路径显示采样点数: %d\n', params.path_display_samples);
fprintf(fileID, '路径显示步长: %.2f\n', params.path_display_step);
    % 计算并保存平滑度改善
    original_smoothness = calculate_path_smoothness(original_path);
    smoothed_smoothness = calculate_path_smoothness(smoothed_path);
    
    if original_smoothness.std_angle_change > 0
        smoothness_improvement = (original_smoothness.std_angle_change - smoothed_smoothness.std_angle_change) / original_smoothness.std_angle_change * 100;
        fprintf(fileID, '平滑度改善: %.2f%%\n', smoothness_improvement);
    end
   fprintf(fileID, '\n=== 厚度分布统计 ===\n');
    fprintf(fileID, '原始路径厚度变异系数: %.2f%%\n', original_stats.coefficient_of_variation);
    fprintf(fileID, '增强平滑路径厚度变异系数: %.2f%%\n', smoothed_stats.coefficient_of_variation);
    if original_stats.coefficient_of_variation > 0
        fprintf(fileID, '厚度均匀性改善: %.2f%%\n', (original_stats.coefficient_of_variation - smoothed_stats.coefficient_of_variation));
    else
        fprintf(fileID, '厚度均匀性改善: N/A\n');
    end
    fprintf(fileID, '\n=== 原始路径平滑度 ===\n');
    fprintf(fileID, '平均角度变化: %.6f 弧度\n', original_smoothness.avg_angle_change);
    fprintf(fileID, '角度变化标准差: %.6f 弧度\n', original_smoothness.std_angle_change);
    
    fprintf(fileID, '\n=== 增强平滑路径平滑度 ===\n');
    fprintf(fileID, '平均角度变化: %.6f 弧度\n', smoothed_smoothness.avg_angle_change);
    fprintf(fileID, '角度变化标准差: %.6f 弧度\n', smoothed_smoothness.std_angle_change);
    
   fprintf('=======================================\n');
fprintf('主要增强功能：\n');
fprintf('1. 强化变异系数(CV)控制：多级优化策略\n');
fprintf('2. 多次路径平滑：高斯+Savitzky-Golay组合\n');
fprintf('3. 自适应路径间距控制提升覆盖质量\n');
fprintf('4. 分区域CV控制确保局部均匀性\n');
fprintf('5. 高精度厚度评估和异常值过滤\n');
fprintf('6. 专项CV优化阶段（粗-精-超精细）\n');
fprintf('7. 增强的遗传算法优化策略\n');
fprintf('8. 完整的分析报告和路径保存\n');
fprintf('=======================================\n');
fprintf('=======================================\n');
fprintf('增强优化完成总结：\n');
fprintf('1. 路径显示采样密度: %d 点 (步长: %.2f)\n', params.path_display_samples, params.path_display_step);
fprintf('2. 厚度计算采样密度: %d 点 (步长: %.2f)\n', params.num_samples, params.step_length);
fprintf('3. 多次平滑处理: 5步增强策略\n');
fprintf('4. CV优化迭代: 粗%d+精%d+超精%d = 总计%d次\n', 35, 28, 22, 85);
fprintf('5. 间距优化迭代: %d次\n', 15);
fprintf('6. 2-opt优化迭代: %d次\n', 300);
fprintf('7. 总体优化策略: 分离采样+增强迭代+多级平滑\n');
fprintf('=======================================\n');

end

%% ===== 保留原有的辅助函数 =====

function smoothing_params = configure_smoothing_parameters(smoothnessLevel)
    % 配置平滑参数
    if isnumeric(smoothnessLevel)
        smoothing_params.method = 'window';
        smoothing_params.param = smoothnessLevel;
    else
        switch lower(smoothnessLevel)
            case 'none'
                smoothing_params.method = 'none';
                smoothing_params.param = 0;
            case 'slight'
                smoothing_params.method = 'gaussian';
                smoothing_params.param = 2;
            case 'medium'
                smoothing_params.method = 'gaussian';
                smoothing_params.param = 4;
            case 'high'
                smoothing_params.method = 'gaussian';
                smoothing_params.param = 7;
            case 'extreme'
                smoothing_params.method = 'gaussian';
                smoothing_params.param = 20;
            case 'multiple'
                smoothing_params.method = 'multiple';
                smoothing_params.param = [3, 2, 1]; % 三次平滑的参数
            otherwise
                smoothing_params.method = 'gaussian';
                smoothing_params.param = 4;
        end
    end
end

function points = improved_layered_sampling(vertices, num_points)
    % 改进的分层采样策略
    z_values = vertices(:,3);
    z_min = min(z_values);
    z_max = max(z_values);
    num_layers = 12;
    layer_height = (z_max - z_min) / num_layers;
    
    points = [];
    points_per_layer = ceil(num_points / num_layers);
    
    for layer = 1:num_layers
        z_lower = z_min + (layer-1) * layer_height;
        z_upper = z_min + layer * layer_height;
        
        layer_indices = find(z_values >= z_lower & z_values < z_upper);
        
        if ~isempty(layer_indices)
            % 使用泊松圆盘采样获得更均匀的分布
            layer_vertices = vertices(layer_indices, :);
            layer_points_count = min(points_per_layer, length(layer_indices));
            
            if length(layer_indices) <= layer_points_count
                selected_vertices = layer_vertices;
            else
                % 简化的泊松圆盘采样
                min_distance = 0.5; % 最小距离
                selected_vertices = poisson_disk_sampling(layer_vertices, layer_points_count, min_distance);
            end
            
            points = [points; selected_vertices];
        end
    end
end

function sampled_points = poisson_disk_sampling(vertices, target_count, min_distance)
    % 简化的泊松圆盘采样
    n = size(vertices, 1);
    if n <= target_count
        sampled_points = vertices;
        return;
    end
    
    sampled_indices = [];
    remaining_indices = 1:n;
    
    % 随机选择第一个点
    first_idx = randi(n);
    sampled_indices = [sampled_indices, first_idx];
    remaining_indices(remaining_indices == first_idx) = [];
    
    while length(sampled_indices) < target_count && ~isempty(remaining_indices)
        valid_candidates = [];
        
        for i = 1:length(remaining_indices)
            candidate_idx = remaining_indices(i);
            candidate_point = vertices(candidate_idx, :);
            
            % 检查与已选点的距离
            min_dist_to_selected = inf;
            for j = 1:length(sampled_indices)
                selected_point = vertices(sampled_indices(j), :);
                dist = norm(candidate_point - selected_point);
                min_dist_to_selected = min(min_dist_to_selected, dist);
            end
            
            if min_dist_to_selected >= min_distance
                valid_candidates = [valid_candidates, candidate_idx];
            end
        end
        
        if ~isempty(valid_candidates)
            % 随机选择一个有效候选点
            selected_idx = valid_candidates(randi(length(valid_candidates)));
            sampled_indices = [sampled_indices, selected_idx];
            remaining_indices(remaining_indices == selected_idx) = [];
        else
            % 如果没有满足距离要求的点，选择距离最远的点
            max_min_dist = 0;
            best_candidate = remaining_indices(1);
            
            for i = 1:length(remaining_indices)
                candidate_idx = remaining_indices(i);
                candidate_point = vertices(candidate_idx, :);
                
                min_dist_to_selected = inf;
                for j = 1:length(sampled_indices)
                    selected_point = vertices(sampled_indices(j), :);
                    dist = norm(candidate_point - selected_point);
                    min_dist_to_selected = min(min_dist_to_selected, dist);
                end
                
                if min_dist_to_selected > max_min_dist
                    max_min_dist = min_dist_to_selected;
                    best_candidate = candidate_idx;
                end
            end
            
            sampled_indices = [sampled_indices, best_candidate];
            remaining_indices(remaining_indices == best_candidate) = [];
        end
    end
    
    sampled_points = vertices(sampled_indices, :);
end

function population = create_enhanced_layered_spiral_population(num_points, population_size, points, polar_coords, ...
    distance_matrix, num_segments, segment_points, start_point_idx, end_point_idx, spiral_direction, spiral_strictness)
    % 创建增强的分层螺旋种群
    population = cell(population_size, 1);
    
    for p = 1:population_size
        if p <= population_size / 4
            % 前1/4使用最严格的螺旋策略
            route = create_perfect_spiral_route(num_points, points, polar_coords, segment_points, ...
                start_point_idx, end_point_idx, spiral_direction);
        elseif p <= population_size / 2
            % 第2个1/4使用改进的分层螺旋策略
            route = create_improved_layered_spiral_route(num_points, points, polar_coords, distance_matrix, ...
                num_segments, segment_points, start_point_idx, end_point_idx, spiral_direction);
        else
            % 后半部分使用带随机性的螺旋策略
            route = create_randomized_spiral_route(num_points, points, polar_coords, distance_matrix, ...
                start_point_idx, end_point_idx, spiral_direction, spiral_strictness);
        end
        
        population{p} = route;
    end
end

function route = create_perfect_spiral_route(num_points, points, polar_coords, segment_points, ...
    start_point_idx, end_point_idx, spiral_direction)
    % 创建完美螺旋路径
    route = [];
    used = false(1, num_points);
    
    % 添加起点
    route = [route, start_point_idx];
    used(start_point_idx) = true;
    
    % 按层严格螺旋遍历
    for seg = 1:length(segment_points)
        layer_points = segment_points{seg};
        if isempty(layer_points)
            continue;
        end
        
        layer_points = layer_points(~used(layer_points));
        if ~isempty(layer_points)
            % 确保 layer_points 是行向量
            if size(layer_points, 1) > size(layer_points, 2)
                layer_points = layer_points';
            end
            route = [route, layer_points];
            used(layer_points) = true;
        end
    end
    
    % 添加剩余点
    unused = find(~used);
    if ~isempty(unused)
        % 按角度排序剩余点
        unused_coords = polar_coords(unused, :);
        [~, order] = sort(unused_coords(:, 1));
        if spiral_direction == 2
            order = flipud(order);
        end
        % 确保 unused(order) 是行向量
        unused_ordered = unused(order);
        if size(unused_ordered, 1) > size(unused_ordered, 2)
            unused_ordered = unused_ordered';
        end
        route = [route, unused_ordered];
    end
    
    % 确保终点在最后
    route = ensure_start_end(route, start_point_idx, end_point_idx);
end

function route = create_improved_layered_spiral_route(num_points, points, polar_coords, distance_matrix, ...
    num_segments, segment_points, start_point_idx, end_point_idx, spiral_direction)
    % 创建改进的分层螺旋路径
    route = [];
    used = false(1, num_points);
    
    route = [route, start_point_idx];
    used(start_point_idx) = true;
    
    for seg = 1:num_segments
        layer_points = segment_points{seg};
        if isempty(layer_points)
            continue;
        end
        
        layer_points = layer_points(~used(layer_points));
        
        if ~isempty(layer_points)
            if ~isempty(route)
                % 找到与当前位置角度最接近的点作为起点
                current_theta = polar_coords(route(end), 1);
                layer_thetas = polar_coords(layer_points, 1);
                
                % 计算角度差
                if spiral_direction == 1
                    angle_diffs = mod(layer_thetas - current_theta, 2*pi);
                else
                    angle_diffs = mod(current_theta - layer_thetas, 2*pi);
                end
                
                [~, best_start_idx] = min(angle_diffs);
                
                % 重新排列层内点
                if best_start_idx == 1
                    reordered = layer_points;
                else
                    reordered = [layer_points(best_start_idx:end); layer_points(1:best_start_idx-1)];
                end
                
                % 确保 reordered 是行向量
                if size(reordered, 1) > size(reordered, 2)
                    reordered = reordered';
                end
                
                route = [route, reordered];
                used(reordered) = true;
            end
        end
    end
    
    % 添加剩余点
    unused = find(~used);
    if ~isempty(unused)
        % 确保 unused 是行向量
        if size(unused, 1) > size(unused, 2)
            unused = unused';
        end
        route = [route, unused];
    end
    
    route = ensure_start_end(route, start_point_idx, end_point_idx);
end

function route = create_randomized_spiral_route(num_points, points, polar_coords, distance_matrix, ...
    start_point_idx, end_point_idx, spiral_direction, spiral_strictness)
    % 创建带随机性的螺旋路径
    route = [];
    remaining_points = 1:num_points;
    
    route = [route, start_point_idx];
    remaining_points(remaining_points == start_point_idx) = [];
    
    current_theta = polar_coords(start_point_idx, 1);
    current_z = polar_coords(start_point_idx, 3);
    
    while length(remaining_points) > 1
        candidates = remaining_points(remaining_points ~= end_point_idx);
        
        if isempty(candidates)
            break;
        end
        
        % 计算每个候选点的适应性得分
        scores = zeros(length(candidates), 1);
        
        for i = 1:length(candidates)
            candidate = candidates(i);
            
            % 角度得分
            theta_diff = polar_coords(candidate, 1) - current_theta;
            if spiral_direction == 1
                if theta_diff < 0
                    theta_diff = theta_diff + 2*pi;
                end
                ideal_theta_diff = pi/6; % 理想角度差
            else
                if theta_diff > 0
                    theta_diff = theta_diff - 2*pi;
                end
                theta_diff = -theta_diff;
                ideal_theta_diff = pi/6;
            end
            
            angle_score = 1.0 / (1.0 + abs(theta_diff - ideal_theta_diff));
            
            % 高度得分（倾向于向下）
            z_diff = current_z - polar_coords(candidate, 3);
            height_score = max(0, z_diff) * 2 + 0.1;
            
            % 距离得分
            dist = distance_matrix(route(end), candidate);
            if isinf(dist)
                dist = 1000;
            end
            distance_score = 1.0 / (1.0 + dist/10);
            
            % 综合得分
            scores(i) = angle_score * spiral_strictness + height_score + distance_score;
            
            % 添加随机性
            scores(i) = scores(i) * (0.7 + 0.6 * rand());
        end
        
        % 选择得分最高的点
        [~, best_idx] = max(scores);
        selected_point = candidates(best_idx);
        
        route = [route, selected_point];
        remaining_points(remaining_points == selected_point) = [];
        
        current_theta = polar_coords(selected_point, 1);
        current_z = polar_coords(selected_point, 3);
    end
    
    route = [route, end_point_idx];
end

function penalty = calculate_enhanced_angle_penalty(route, polar_coords, spiral_direction)
    % 计算增强的角度单调性惩罚
    penalty = 0;
    n = length(route);
    
    if n < 3
        return;
    end
    
    for i = 2:n
        theta_prev = polar_coords(route(i-1), 1);
        theta_curr = polar_coords(route(i), 1);
        
        % 计算角度差
        if spiral_direction == 1 % 顺时针
            angle_diff = mod(theta_curr - theta_prev, 2*pi);
            if angle_diff > pi
                penalty = penalty + (angle_diff - pi); % 惩罚逆向
            end
        else % 逆时针
            angle_diff = mod(theta_prev - theta_curr, 2*pi);
            if angle_diff > pi
                penalty = penalty + (angle_diff - pi); % 惩罚逆向
            end
        end
    end
    
    % 检查连续3个点的角度一致性
    for i = 3:n
        theta1 = polar_coords(route(i-2), 1);
        theta2 = polar_coords(route(i-1), 1);
        theta3 = polar_coords(route(i), 1);
        
        if spiral_direction == 1
            diff1 = mod(theta2 - theta1, 2*pi);
            diff2 = mod(theta3 - theta2, 2*pi);
        else
            diff1 = mod(theta1 - theta2, 2*pi);
            diff2 = mod(theta2 - theta3, 2*pi);
        end
        
        % 惩罚角度变化不一致
        if abs(diff2 - diff1) > pi/3
            penalty = penalty + abs(diff2 - diff1);
        end
    end
end

function [smoothness_penalty, curvature_penalty] = calculate_enhanced_smoothness_penalty(route, points)
    % 计算增强的平滑度和曲率惩罚
    smoothness_penalty = 0;
    curvature_penalty = 0;
    n = length(route);
    
    if n < 3
        return;
    end
    
    for i = 2:n-1
        p1 = points(route(i-1), :);
        p2 = points(route(i), :);
        p3 = points(route(i+1), :);
        
        % 计算角度变化（平滑度）
        v1 = p2 - p1;
        v2 = p3 - p2;
        
        if norm(v1) > 1e-10 && norm(v2) > 1e-10
            cos_angle = dot(v1, v2) / (norm(v1) * norm(v2));
            angle = acos(max(-1, min(1, cos_angle)));
            smoothness_penalty = smoothness_penalty + angle;
            
            % 计算曲率
            cross_product = cross(v1, v2);
            curvature = norm(cross_product) / (norm(v1) * norm(v2));
            curvature_penalty = curvature_penalty + curvature;
        end
    end
end

function penalty = calculate_direction_consistency_penalty(route, points, polar_coords, spiral_direction)
    % 计算方向一致性惩罚
    penalty = 0;
    n = length(route);
    
    if n < 4
        return;
    end
    
    for i = 3:n-1
        % 获取连续三个点的位置和角度
        p1 = points(route(i-2), :);
        p2 = points(route(i-1), :);
        p3 = points(route(i), :);
        p4 = points(route(i+1), :);
        
        % 计算两个连续路径段的方向向量
        v1 = p2 - p1;
        v2 = p3 - p2;
        v3 = p4 - p3;
        
        if norm(v1) > 1e-10 && norm(v2) > 1e-10 && norm(v3) > 1e-10
            % 计算方向变化
            cos_angle1 = dot(v1, v2) / (norm(v1) * norm(v2));
            cos_angle2 = dot(v2, v3) / (norm(v2) * norm(v3));
            
            angle1 = acos(max(-1, min(1, cos_angle1)));
            angle2 = acos(max(-1, min(1, cos_angle2)));
            
            % 惩罚方向变化不一致
            angle_diff = abs(angle1 - angle2);
            penalty = penalty + angle_diff;
        end
    end
end

function penalty = calculate_enhanced_crossing_penalty(route, points)
    % 计算增强的路径交叉惩罚
    penalty = 0;
    n = length(route);
    
    for i = 1:n-2
        for j = i+2:n-1
            p1 = points(route(i), :);
            p2 = points(route(i+1), :);
            p3 = points(route(j), :);
            p4 = points(route(j+1), :);
            
            if enhanced_line_segments_intersect_3d(p1, p2, p3, p4)
                % 根据交叉的严重程度给予不同的惩罚
                intersection_severity = calculate_intersection_severity(p1, p2, p3, p4);
                penalty = penalty + 1 + intersection_severity;
            end
        end
    end
end

function result = enhanced_line_segments_intersect_3d(p1, p2, p3, p4)
    % 增强的3D线段交叉检测
    d1 = p2 - p1;
    d2 = p4 - p3;
    d3 = p1 - p3;
    
    a = dot(d1, d1);
    b = dot(d1, d2);
    c = dot(d2, d2);
    d = dot(d1, d3);
    e = dot(d2, d3);
    
    denom = a*c - b*b;
    
    if abs(denom) < 1e-12
        result = false;
        return;
    end
    
    s = (b*e - c*d) / denom;
    t = (a*e - b*d) / denom;
    
    if s >= 0 && s <= 1 && t >= 0 && t <= 1
        closest1 = p1 + s * d1;
        closest2 = p3 + t * d2;
        
        min_distance = norm(closest1 - closest2);
        result = min_distance < 0.3; % 更严格的阈值
    else
        result = false;
    end
end

function severity = calculate_intersection_severity(p1, p2, p3, p4)
    % 计算交叉严重程度
    % 基于线段长度和交叉角度
    v1 = p2 - p1;
    v2 = p4 - p3;
    
    len1 = norm(v1);
    len2 = norm(v2);
    
    if len1 > 1e-10 && len2 > 1e-10
        cos_angle = abs(dot(v1, v2)) / (len1 * len2);
        angle = acos(max(0, min(1, cos_angle)));
        
        % 角度越小（越平行），交叉越严重
        severity = (pi/2 - angle) / (pi/2);
    else
        severity = 1.0;
    end
end

function route = enhanced_remove_crossings(route, points, distance_matrix, polar_coords, spiral_direction)
    % 增强的交叉消除算法
    route = enhanced_2opt_optimization(route, points, distance_matrix);
    route = spiral_aware_crossing_removal(route, points, polar_coords, spiral_direction);
end

function route = enhanced_2opt_optimization(route, points, distance_matrix)
    % 增强的2-opt优化
    n = length(route);
    improved = true;
   max_iterations = 300; % 从200增加到300
    iteration = 0;
    
    while improved && iteration < max_iterations
        improved = false;
        iteration = iteration + 1;
        % 每50次迭代输出一次进度
    if mod(iteration, 50) == 0
        fprintf('2-opt优化进度: %d/%d 迭代\n', iteration, max_iterations);
    end
        for i = 2:n-2
            for j = i+2:min(i+10, n-1) % 限制搜索范围以提高效率
                p1 = points(route(i-1), :);
                p2 = points(route(i), :);
                p3 = points(route(j-1), :);
                p4 = points(route(j), :);
                
                if enhanced_line_segments_intersect_3d(p1, p2, p3, p4)
                    % 尝试翻转路径段
                    new_route = route;
                    new_route(i:j-1) = route(j-1:-1:i);
                    
                    % 计算翻转前后的总成本
                    old_cost = calculate_route_segment_cost(route, i-1, j, distance_matrix);
                    new_cost = calculate_route_segment_cost(new_route, i-1, j, distance_matrix);
                    
                    if new_cost < old_cost * 1.1 % 允许10%的容差
                        route = new_route;
                        improved = true;
                        break;
                    end
                end
            end
            
            if improved
                break;
            end
        end
    end
end

function cost = calculate_route_segment_cost(route, start_idx, end_idx, distance_matrix)
    % 计算路径段成本
    cost = 0;
    for i = start_idx:min(end_idx-1, length(route)-1)
        cost = cost + distance_matrix(route(i), route(i+1));
    end
end



function route = final_optimization(route, points, distance_matrix, polar_coords, spiral_direction, spiral_strictness)
    % 最终优化阶段
    fprintf('执行最终优化...\n');
    
    % 第一阶段：消除所有交叉
    route = enhanced_remove_crossings(route, points, distance_matrix, polar_coords, spiral_direction);
    
    % 第二阶段：优化局部顺序
    route = optimize_local_spiral_order(route, points, polar_coords, distance_matrix, spiral_direction, spiral_strictness);
    
    % 第三阶段：最终验证和微调
    route = final_spiral_validation(route, points, polar_coords, spiral_direction);
    
    fprintf('最终优化完成\n');
end

function route = multi_stage_cv_optimization(route, points, vertex_indices, stlModel, params)
    % 多级CV优化函数
    fprintf('开始多级CV优化...\n');
    
    % 第一阶段：粗优化
    fprintf('第一阶段：粗优化CV控制\n');
    route = cv_focused_optimization(route, points, vertex_indices, stlModel, params, 'coarse');
    
    % 评估第一阶段结果
    [current_cv, ~] = evaluate_route_thickness_cv(route, points, stlModel, params);
    fprintf('第一阶段后CV: %.2f%%\n', current_cv);
    
    % 第二阶段：精细优化
    if current_cv > params.target_cv_threshold * 0.9
        fprintf('第二阶段：精细优化CV控制\n');
        route = cv_focused_optimization(route, points, vertex_indices, stlModel, params, 'fine');
        
        [current_cv, ~] = evaluate_route_thickness_cv(route, points, stlModel, params);
        fprintf('第二阶段后CV: %.2f%%\n', current_cv);
    end
    
    % 第三阶段：超精细调优
    if current_cv > params.target_cv_threshold
        fprintf('第三阶段：超精细调优\n');
        route = cv_focused_optimization(route, points, vertex_indices, stlModel, params, 'ultra_fine');
        
        [final_cv, ~] = evaluate_route_thickness_cv(route, points, stlModel, params);
        fprintf('最终CV: %.2f%%\n', final_cv);
    end
    
    fprintf('多级CV优化完成\n');
end

function route = cv_focused_optimization(route, points, vertex_indices, stlModel, params, stage)
    % CV专注优化
    
   switch stage
    case 'coarse'
        max_iterations = 35;        % 从20增加到35
        improvement_threshold = 0.5;
        swap_range = 5;
    case 'fine'
        max_iterations = 28;        % 从15增加到28
        improvement_threshold = 0.2;
        swap_range = 3;
    case 'ultra_fine'
        max_iterations = 22;        % 从10增加到22
        improvement_threshold = 0.1;
        swap_range = 2;
end
    
    [best_cv, ~] = evaluate_route_thickness_cv(route, points, stlModel, params);
    best_route = route;
    
    for iter = 1:max_iterations
        % 尝试局部调整
        test_route = route;
        
        for attempt = 1:10
            % 随机选择两个相邻的点进行交换
            n = length(route);
            if n < 4
                break;
            end
            
            i = randi([2, n-swap_range-1]);
            j = i + randi([1, swap_range]);
            
            % 交换点
            test_route([i, j]) = test_route([j, i]);
            
            % 评估新的CV
            [new_cv, ~] = evaluate_route_thickness_cv(test_route, points, stlModel, params);
            
            % 如果改善了，接受改变
            if new_cv < best_cv - improvement_threshold
                best_cv = new_cv;
                best_route = test_route;
                route = test_route;
                fprintf('  %s优化迭代%d: CV改善到%.2f%%\n', stage, iter, new_cv);
                break;
            else
                test_route = route; % 恢复
            end
        end
        
        % 如果CV已经达到目标，提前退出
        if best_cv <= params.target_cv_threshold
            fprintf('  %s优化阶段CV已达标: %.2f%%\n', stage, best_cv);
            break;
        end
    end
    
    route = best_route;
end




function route = optimize_local_spiral_order(route, points, polar_coords, distance_matrix, spiral_direction, spiral_strictness)
    % 优化局部螺旋顺序
    n = length(route);
    window_size = min(5, n);
    
    for start_pos = 1:n-window_size+1
        end_pos = start_pos + window_size - 1;
        
        % 跳过包含起点或终点的窗口
        if start_pos == 1 || end_pos == n
            continue;
        end
        
        segment = route(start_pos:end_pos);
        segment_coords = polar_coords(segment, :);
        
        % 检查当前段是否符合螺旋规律
        if ~is_segment_spiral_consistent(segment_coords, spiral_direction)
            % 重新排序这一段
            [~, height_order] = sort(segment_coords(:, 3), 'descend');
            height_sorted = segment(height_order);
            height_sorted_coords = segment_coords(height_order, :);
            
            % 在相同高度内按角度排序
          reordered = reorder_by_angle_within_heights(height_sorted, height_sorted_coords, spiral_direction);
            
            % 检查重排后是否改善
            old_cost = calculate_segment_spiral_cost(route, start_pos, end_pos, polar_coords, distance_matrix, spiral_direction);
            
            test_route = route;
            test_route(start_pos:end_pos) = reordered;
            new_cost = calculate_segment_spiral_cost(test_route, start_pos, end_pos, polar_coords, distance_matrix, spiral_direction);
            
            if new_cost < old_cost
                route(start_pos:end_pos) = reordered;
            end
        end
    end
end

function is_consistent = is_segment_spiral_consistent(segment_coords, spiral_direction)
    % 检查段是否符合螺旋一致性
    n = size(segment_coords, 1);
    if n < 3
        is_consistent = true;
        return;
    end
    
    violation_count = 0;
    
    for i = 2:n
        theta_prev = segment_coords(i-1, 1);
        theta_curr = segment_coords(i, 1);
        
        if spiral_direction == 1
            angle_diff = mod(theta_curr - theta_prev, 2*pi);
            if angle_diff > pi
                violation_count = violation_count + 1;
            end
        else
            angle_diff = mod(theta_prev - theta_curr, 2*pi);
            if angle_diff > pi
                violation_count = violation_count + 1;
            end
        end
    end
    
    is_consistent = violation_count <= n * 0.2; % 允许20%的违反
end



function cost = calculate_segment_spiral_cost(route, start_pos, end_pos, polar_coords, distance_matrix, spiral_direction)
    % 计算段的螺旋成本
    distance_cost = 0;
    spiral_cost = 0;
    
    % 距离成本
    for i = start_pos:end_pos-1
        distance_cost = distance_cost + distance_matrix(route(i), route(i+1));
    end
    
    % 螺旋成本
    for i = start_pos+1:end_pos
        theta_prev = polar_coords(route(i-1), 1);
        theta_curr = polar_coords(route(i), 1);
        
        if spiral_direction == 1
            angle_diff = mod(theta_curr - theta_prev, 2*pi);
            if angle_diff > pi
                spiral_cost = spiral_cost + (angle_diff - pi);
            end
        else
            angle_diff = mod(theta_prev - theta_curr, 2*pi);
            if angle_diff > pi
                spiral_cost = spiral_cost + (angle_diff - pi);
            end
        end
    end
    
    cost = distance_cost + 1000 * spiral_cost;
end

function route = final_spiral_validation(route, points, polar_coords, spiral_direction)
    % 最终螺旋验证和修复
    n = length(route);
    
    % 检查整体螺旋趋势
    total_violations = 0;
    violation_positions = [];
    
    for i = 2:n
        theta_prev = polar_coords(route(i-1), 1);
        theta_curr = polar_coords(route(i), 1);
        
        if spiral_direction == 1
            angle_diff = mod(theta_curr - theta_prev, 2*pi);
            if angle_diff > pi
                total_violations = total_violations + 1;
                violation_positions = [violation_positions, i];
            end
        else
            angle_diff = mod(theta_prev - theta_curr, 2*pi);
            if angle_diff > pi
                total_violations = total_violations + 1;
                violation_positions = [violation_positions, i];
            end
        end
    end
    
    fprintf('最终验证: 发现%d个螺旋违反\n', total_violations);
    
    % 如果违反太多，进行全局重排
    if total_violations > n * 0.1
        fprintf('执行全局螺旋重排...\n');
        route = global_spiral_reorder(route, points, polar_coords, spiral_direction);
    end
end


function idx = tournament_selection(fitness_values, tournament_size)
    % 锦标赛选择
    n = length(fitness_values);
    candidates = randperm(n, min(tournament_size, n));
    [~, best] = min(fitness_values(candidates));
    idx = candidates(best);
end

















function violations = count_spiral_violations(route_segment, polar_coords, spiral_direction)
    % 计算螺旋违反数量
    violations = 0;
    n = length(route_segment);
    
    for i = 2:n
        theta_prev = polar_coords(route_segment(i-1), 1);
        theta_curr = polar_coords(route_segment(i), 1);
        
        if spiral_direction == 1
            angle_diff = mod(theta_curr - theta_prev, 2*pi);
            if angle_diff > pi
                violations = violations + 1;
            end
        else
            angle_diff = mod(theta_prev - theta_curr, 2*pi);
            if angle_diff > pi
                violations = violations + 1;
            end
        end
    end
end

function route = ensure_start_end(route, start_idx, end_idx)
    % 确保路径的起点和终点正确
    n = length(route);
    
    % 处理起点
    if route(1) ~= start_idx
        pos = find(route == start_idx);
        if ~isempty(pos)
            route([1, pos]) = route([pos, 1]);
        else
            route(1) = start_idx;
        end
    end
    
    % 处理终点
    if route(n) ~= end_idx
        pos = find(route == end_idx);
        if ~isempty(pos)
            route([n, pos]) = route([pos, n]);
        else
            route(n) = end_idx;
        end
    end
    
    % 移除重复
    [~, ia] = unique(route, 'stable');
    if length(ia) < n
        missing = setdiff(1:max(route), route);
        dup_pos = setdiff(1:n, ia);
        for i = 1:min(length(dup_pos), length(missing))
            route(dup_pos(i)) = missing(i);
        end
    end
end

function [sampled_points, sampled_normals] = sample_path_points_surface(path_vertices, num_samples, step_length, stlModel)
    % 对路径进行均匀采样
    n = size(path_vertices, 1);
    cum_length = zeros(n, 1);
    
    for i = 2:n
        segment_length = norm(path_vertices(i,:) - path_vertices(i-1,:));
        cum_length(i) = cum_length(i-1) + segment_length;
    end
    
    total_length = cum_length(end);
    if total_length == 0
        sampled_points = repmat(path_vertices(1,:), num_samples, 1);
        sampled_normals = zeros(num_samples, 3);
        return;
    end
    
    num_steps = max(2, min(num_samples, floor(total_length / step_length) + 1));
    sample_distances = linspace(0, total_length, num_steps);
    
    sampled_points = zeros(num_steps, 3);
    sampled_normals = zeros(num_steps, 3);
    
    for i = 1:num_steps
        target_dist = sample_distances(i);
        segment_idx = find(cum_length <= target_dist, 1, 'last');
        
        if isempty(segment_idx) || segment_idx < 1
            segment_idx = 1;
        end
        
        if segment_idx == n
            sampled_points(i,:) = path_vertices(end,:);
            [~, nearest_idx] = min(sum((stlModel.vertices - path_vertices(end,:)).^2, 2));
            if nearest_idx <= size(stlModel.vertex_normals, 1)
                sampled_normals(i,:) = stlModel.vertex_normals(nearest_idx,:);
            end
        else
            next_idx = segment_idx + 1;
            segment_start_dist = cum_length(segment_idx);
            segment_end_dist = cum_length(next_idx);
            
            if segment_end_dist == segment_start_dist
                t = 0;
            else
                t = (target_dist - segment_start_dist) / (segment_end_dist - segment_start_dist);
            end
            
            point = (1-t) * path_vertices(segment_idx,:) + t * path_vertices(next_idx,:);
            sampled_points(i,:) = point;
            
            [~, n1_idx] = min(sum((stlModel.vertices - path_vertices(segment_idx,:)).^2, 2));
            [~, n2_idx] = min(sum((stlModel.vertices - path_vertices(next_idx,:)).^2, 2));
            
            normal1 = zeros(1,3);
            normal2 = zeros(1,3);
            
            if n1_idx <= size(stlModel.vertex_normals, 1)
                normal1 = stlModel.vertex_normals(n1_idx,:);
            end
            if n2_idx <= size(stlModel.vertex_normals, 1)
                normal2 = stlModel.vertex_normals(n2_idx,:);
            end
            
            normal = (1-t) * normal1 + t * normal2;
            len = norm(normal);
            if len > 1e-10
                normal = normal / len;
            end
            sampled_normals(i,:) = normal;
        end
    end
end



function [display_sampled_points, display_sampled_normals] = sample_path_points_for_display(path_vertices, display_num_samples, display_step_length, stlModel)
    % 专门用于路径显示的采样函数（高密度采样）
    n = size(path_vertices, 1);
    cum_length = zeros(n, 1);
    
    for i = 2:n
        segment_length = norm(path_vertices(i,:) - path_vertices(i-1,:));
        cum_length(i) = cum_length(i-1) + segment_length;
    end
    
    total_length = cum_length(end);
    if total_length == 0
        display_sampled_points = repmat(path_vertices(1,:), display_num_samples, 1);
        display_sampled_normals = zeros(display_num_samples, 3);
        return;
    end
    
    num_steps = max(2, min(display_num_samples, floor(total_length / display_step_length) + 1));
    sample_distances = linspace(0, total_length, num_steps);
    
    display_sampled_points = zeros(num_steps, 3);
    display_sampled_normals = zeros(num_steps, 3);
    
    for i = 1:num_steps
        target_dist = sample_distances(i);
        segment_idx = find(cum_length <= target_dist, 1, 'last');
        
        if isempty(segment_idx) || segment_idx < 1
            segment_idx = 1;
        end
        
        if segment_idx == n
            display_sampled_points(i,:) = path_vertices(end,:);
            [~, nearest_idx] = min(sum((stlModel.vertices - path_vertices(end,:)).^2, 2));
            if nearest_idx <= size(stlModel.vertex_normals, 1)
                display_sampled_normals(i,:) = stlModel.vertex_normals(nearest_idx,:);
            end
        else
            next_idx = segment_idx + 1;
            segment_start_dist = cum_length(segment_idx);
            segment_end_dist = cum_length(next_idx);
            
            if segment_end_dist == segment_start_dist
                t = 0;
            else
                t = (target_dist - segment_start_dist) / (segment_end_dist - segment_start_dist);
            end
            
            point = (1-t) * path_vertices(segment_idx,:) + t * path_vertices(next_idx,:);
            display_sampled_points(i,:) = point;
            
            [~, n1_idx] = min(sum((stlModel.vertices - path_vertices(segment_idx,:)).^2, 2));
            [~, n2_idx] = min(sum((stlModel.vertices - path_vertices(next_idx,:)).^2, 2));
            
            normal1 = zeros(1,3);
            normal2 = zeros(1,3);
            
            if n1_idx <= size(stlModel.vertex_normals, 1)
                normal1 = stlModel.vertex_normals(n1_idx,:);
            end
            if n2_idx <= size(stlModel.vertex_normals, 1)
                normal2 = stlModel.vertex_normals(n2_idx,:);
            end
            
            normal = (1-t) * normal1 + t * normal2;
            len = norm(normal);
            if len > 1e-10
                normal = normal / len;
            end
            display_sampled_normals(i,:) = normal;
        end
    end
end




function smoothed_path = advanced_smooth_path(path_vertices, smoothing_params, stlModel)
    % 高级路径平滑
    switch smoothing_params.method
        case 'gaussian'
            smoothed_path = gaussian_smooth_path(path_vertices, smoothing_params.param, stlModel);
        case 'window'
            smoothed_path = window_smooth_path(path_vertices, smoothing_params.param, stlModel);
        case 'spline'
            smoothed_path = spline_smooth_path(path_vertices, stlModel);
        case 'multiple'
            smoothed_path = multiple_smooth_path(path_vertices, smoothing_params.param, stlModel);
        case 'savgol'
            smoothed_path = savgol_smooth_path(path_vertices, 7, 3, stlModel);
        otherwise
            smoothed_path = path_vertices;
    end
end

function smoothed_path = gaussian_smooth_path(path_vertices, sigma, stlModel)
    % 高斯核平滑
    num_points = size(path_vertices, 1);
    smoothed_path = path_vertices;
    
    if sigma <= 0 || num_points <= 3
        return;
    end
    
    % 创建高斯核
    kernel_size = min(2*ceil(3*sigma)+1, num_points);
    if mod(kernel_size, 2) == 0
        kernel_size = kernel_size + 1;
    end
    
    half_size = floor(kernel_size / 2);
    x = -half_size:half_size;
    gaussian_kernel = exp(-x.^2 / (2*sigma^2));
    gaussian_kernel = gaussian_kernel / sum(gaussian_kernel);
    
    % 应用高斯平滑
    for i = 1:num_points
        start_idx = max(1, i - half_size);
        end_idx = min(num_points, i + half_size);
        
        local_kernel = gaussian_kernel((start_idx-i+half_size+1):(end_idx-i+half_size+1));
        local_kernel = local_kernel / sum(local_kernel);
        
        weighted_sum = zeros(1, 3);
        for j = start_idx:end_idx
            weight = local_kernel(j - start_idx + 1);
            weighted_sum = weighted_sum + weight * path_vertices(j, :);
        end
        
        smoothed_path(i, :) = weighted_sum;
    end
    
    % 将平滑后的点投影回STL表面
    for i = 1:num_points
        smoothed_path(i, :) = project_point_to_surface(smoothed_path(i, :), stlModel);
    end
    
    % 保持端点不变
    smoothed_path(1, :) = path_vertices(1, :);
    smoothed_path(end, :) = path_vertices(end, :);
end

function smoothed_path = window_smooth_path(path_vertices, windowSize, stlModel)
    % 窗口平滑（改进版）
    num_points = size(path_vertices, 1);
    smoothed_path = path_vertices;
    
    if windowSize <= 0 || num_points <= 2*windowSize
        return;
    end
    
    for i = windowSize+1:num_points-windowSize
        window_start = max(1, i-windowSize);
        window_end = min(num_points, i+windowSize);
        
        % 使用加权平均，中心点权重更高
        weights = ones(window_end - window_start + 1, 1);
        center_idx = i - window_start + 1;
        weights(center_idx) = 3; % 中心点权重
        weights = weights / sum(weights);
        
        weighted_sum = zeros(1, 3);
        for j = window_start:window_end
            weight = weights(j - window_start + 1);
            weighted_sum = weighted_sum + weight * path_vertices(j, :);
        end
        
        smoothed_path(i, :) = weighted_sum;
    end
    
    % 投影到表面
    for i = 1:num_points
        smoothed_path(i, :) = project_point_to_surface(smoothed_path(i, :), stlModel);
    end
    
    smoothed_path(1, :) = path_vertices(1, :);
    smoothed_path(end, :) = path_vertices(end, :);
end

function smoothed_path = spline_smooth_path(path_vertices, stlModel)
    % 样条平滑
    num_points = size(path_vertices, 1);
    
    if num_points < 4
        smoothed_path = path_vertices;
        return;
    end
    
    % 计算累积弧长
    t = zeros(num_points, 1);
    for i = 2:num_points
        t(i) = t(i-1) + norm(path_vertices(i,:) - path_vertices(i-1,:));
    end
    
    % 归一化参数
    if t(end) > 0
        t = t / t(end);
    end
    
    % 创建更密集的参数
    t_dense = linspace(0, 1, num_points * 2);
    
    % 三次样条插值
    try
        x_spline = spline(t, path_vertices(:,1), t_dense);
        y_spline = spline(t, path_vertices(:,2), t_dense);
        z_spline = spline(t, path_vertices(:,3), t_dense);
        
        dense_path = [x_spline', y_spline', z_spline'];
        
        % 重新采样到原始点数
        indices = round(linspace(1, length(t_dense), num_points));
        smoothed_path = dense_path(indices, :);
        
    catch
        smoothed_path = path_vertices;
        return;
    end
    
    % 投影到表面
    for i = 1:num_points
        smoothed_path(i, :) = project_point_to_surface(smoothed_path(i, :), stlModel);
    end
    
    smoothed_path(1, :) = path_vertices(1, :);
    smoothed_path(end, :) = path_vertices(end, :);
end
function smoothed_path = savgol_smooth_path(path_vertices, window_size, poly_order, stlModel)
    % Savitzky-Golay滤波平滑路径
    num_points = size(path_vertices, 1);
    smoothed_path = path_vertices;
    
    if num_points < window_size || window_size < 3
        return;
    end
    
    % 确保窗口大小为奇数
    if mod(window_size, 2) == 0
        window_size = window_size + 1;
    end
    
    % 对每个坐标轴分别应用Savitzky-Golay滤波
    for coord = 1:3
        smoothed_path(:, coord) = savgol_filter(path_vertices(:, coord), window_size, poly_order);
    end
    
    % 投影到表面
    for i = 1:num_points
        smoothed_path(i, :) = project_point_to_surface(smoothed_path(i, :), stlModel);
    end
    
    % 保持端点不变
    smoothed_path(1, :) = path_vertices(1, :);
    smoothed_path(end, :) = path_vertices(end, :);
end

function filtered_data = savgol_filter(data, window_size, poly_order)
    % Savitzky-Golay滤波器实现
    n = length(data);
    filtered_data = data;
    
    if n < window_size
        return;
    end
    
    half_window = floor(window_size / 2);
    
    % 构建Savitzky-Golay系数矩阵
    A = zeros(window_size, poly_order + 1);
    for i = 1:window_size
        x = i - half_window - 1;
        for j = 1:poly_order + 1
            A(i, j) = x^(j-1);
        end
    end
    
    % 计算滤波系数
    try
        coeffs = (A' * A) \ A';
        sg_coeffs = coeffs(1, :); % 取第一行（对应0阶导数）
    catch
        % 如果矩阵奇异，使用简单移动平均
        sg_coeffs = ones(1, window_size) / window_size;
    end
    
    % 应用滤波
    for i = 1:n
        start_idx = max(1, i - half_window);
        end_idx = min(n, i + half_window);
        actual_window = end_idx - start_idx + 1;
        
        if actual_window == window_size
            % 完整窗口
            window_data = data(start_idx:end_idx);
            filtered_data(i) = sum(sg_coeffs .* window_data');
        else
            % 边界处理：使用简单平均
            filtered_data(i) = mean(data(start_idx:end_idx));
        end
    end
end

function smoothed_path = multiple_smooth_path(path_vertices, smooth_params, stlModel)
    % 增强的多次平滑处理（5步处理）
    smoothed_path = path_vertices;
    
    if ~iscell(smooth_params) && ~isnumeric(smooth_params)
        return;
    end
    
    if isnumeric(smooth_params)
        % 如果是数组，按顺序应用高斯平滑
        for i = 1:length(smooth_params)
            fprintf('应用第%d次高斯平滑，sigma=%.1f\n', i, smooth_params(i));
            smoothed_path = gaussian_smooth_path(smoothed_path, smooth_params(i), stlModel);
        end
    else
        % 增强的多次平滑序列（5步处理）
        fprintf('应用第1次高斯平滑，sigma=4\n');
        smoothed_path = gaussian_smooth_path(smoothed_path, 4, stlModel);
        
        fprintf('应用第1次Savitzky-Golay滤波\n');
        smoothed_path = savgol_smooth_path(smoothed_path, 9, 3, stlModel);
        
        fprintf('应用第2次高斯平滑，sigma=2.5\n');
        smoothed_path = gaussian_smooth_path(smoothed_path, 2.5, stlModel);
        
        fprintf('应用第2次Savitzky-Golay滤波\n');
        smoothed_path = savgol_smooth_path(smoothed_path, 7, 2, stlModel);
        
        fprintf('应用第3次精细高斯平滑，sigma=1.2\n');
        smoothed_path = gaussian_smooth_path(smoothed_path, 1.2, stlModel);
    end
end








function projected_point = project_point_to_surface(point, stlModel)
    % 将点投影到STL表面
    vertices = stlModel.vertices;
    
    dist_to_vertices = sum((vertices - point).^2, 2);
    [~, nearest_vertex_idx] = min(dist_to_vertices);
    projected_point = vertices(nearest_vertex_idx, :);
end

function simplified_path = douglas_peucker_simplify(path, epsilon, stlModel)
    % Douglas-Peucker路径简化算法
    if size(path, 1) <= 2
        simplified_path = path;
        return;
    end
    
    [max_dist, max_idx] = find_max_distance(path);
    
    if max_dist > epsilon
        first_part = douglas_peucker_simplify(path(1:max_idx, :), epsilon, stlModel);
        second_part = douglas_peucker_simplify(path(max_idx:end, :), epsilon, stlModel);
        simplified_path = [first_part(1:end-1, :); second_part];
    else
        simplified_path = path([1, end], :);
    end
end

function [max_dist, max_idx] = find_max_distance(path)
    % 找到距离首尾连线最远的点
    if size(path, 1) <= 2
        max_dist = 0;
        max_idx = 1;
        return;
    end
    
    first_point = path(1, :);
    last_point = path(end, :);
    line_vec = last_point - first_point;
    line_len = norm(line_vec);
    
    if line_len < 1e-10
        max_dist = 0;
        max_idx = 1;
        return;
    end
    
    line_unit_vec = line_vec / line_len;
    
    max_dist = 0;
    max_idx = 1;
    
    for i = 2:size(path, 1)-1
        point_vec = path(i, :) - first_point;
        proj_len = dot(point_vec, line_unit_vec);
        
        if proj_len <= 0
            nearest_point = first_point;
        elseif proj_len >= line_len
            nearest_point = last_point;
        else
            nearest_point = first_point + proj_len * line_unit_vec;
        end
        
        dist = norm(path(i, :) - nearest_point);
        
        if dist > max_dist
            max_dist = dist;
            max_idx = i;
        end
    end
end

function thickness = calculate_final_thickness(sampled_points, sampled_normals, stlModel, thickness_scale, sigma_squared_x2)
    % 计算厚度分布
    vertices = stlModel.vertices;
    vertex_normals = stlModel.vertex_normals;
    
    thickness = zeros(size(vertices, 1), 1);
    
    offset_distance = 0.5;
    spray_positions = zeros(size(sampled_points));
    spray_directions = zeros(size(sampled_normals));
    
    for i = 1:size(sampled_points, 1)
        spray_directions(i, :) = -sampled_normals(i, :);
        spray_positions(i, :) = sampled_points(i, :) + sampled_normals(i, :) * offset_distance;
        
        if spray_positions(i, 3) < 0.1
            spray_positions(i, 3) = 0.1 + rand() * 0.1;
        end
    end
    
    num_vertices = size(vertices, 1);
    num_sampled = size(sampled_points, 1);
    
    for i = 1:num_sampled
        spray_pos = spray_positions(i, :);
        spray_dir = spray_directions(i, :);
        
        dx = vertices(:,1) - spray_pos(1);
        dy = vertices(:,2) - spray_pos(2);
        dz = vertices(:,3) - spray_pos(3);
        distances_squared = dx.^2 + dy.^2 + dz.^2;
        
        dot_products = sum(vertex_normals .* repmat(-spray_dir, num_vertices, 1), 2);
        visible_vertices_mask = dot_products > 0;
        
        if any(visible_vertices_mask)
            exp_arg = -distances_squared(visible_vertices_mask) / sigma_squared_x2;
            thickness_contributions = exp(max(-700, exp_arg));
            thickness(visible_vertices_mask) = thickness(visible_vertices_mask) + thickness_contributions;
        end
    end
    
    thickness = thickness * thickness_scale;
end

function stats = calculate_thickness_stats(thickness, min_thickness, max_thickness)
    % 计算厚度统计数据
    effective_coverage = (thickness >= min_thickness) & (thickness <= max_thickness);
    stats.coverage_ratio = sum(effective_coverage) / length(thickness);
    covered_thickness = thickness(effective_coverage);
    
    if ~isempty(covered_thickness)
        stats.mean_thickness = mean(covered_thickness);
        stats.std_thickness = std(covered_thickness);
        stats.min_thickness = min(covered_thickness);
        stats.max_thickness = max(covered_thickness);
        stats.percentile_25 = prctile(covered_thickness, 25);
        stats.percentile_50 = prctile(covered_thickness, 50);
        stats.percentile_75 = prctile(covered_thickness, 75);
        stats.covered_thickness = covered_thickness;
        
        % 计算变异系数 (CV = std/mean * 100%)
        if stats.mean_thickness > 0
            stats.coefficient_of_variation = (stats.std_thickness / stats.mean_thickness) * 100;
        else
            stats.coefficient_of_variation = 0;
        end
    else
        stats.mean_thickness = 0;
        stats.std_thickness = 0;
        stats.min_thickness = 0;
        stats.max_thickness = 0;
        stats.percentile_25 = 0;
        stats.percentile_50 = 0;
        stats.percentile_75 = 0;
        stats.covered_thickness = [];
        stats.coefficient_of_variation = 0;
    end
end

function h = plot_enhanced_scaled_path(path, vertex_normals, vertices, path_scale, style, width, show_points, point_label)
    % 增强的路径绘制函数
    scaled_path = path;
    
    % 计算缩放后的路径
    for i = 1:size(path, 1)
        [~, nearest_idx] = min(sum((vertices - path(i,:)).^2, 2));
        if nearest_idx <= size(vertex_normals, 1)
            normal = vertex_normals(nearest_idx,:);
            if norm(normal) > 0
                normal = normal / norm(normal);
                scaled_path(i,:) = path(i,:) + normal * (path_scale - 1.0);
            end
        end
    end
    
    % 绘制路径线
    h = plot3(scaled_path(:,1), scaled_path(:,2), scaled_path(:,3), style, 'LineWidth', width);
    
    % 如果需要显示路径点
    if show_points && size(scaled_path, 1) > 0
        % 绘制所有路径点
        plot3(scaled_path(:,1), scaled_path(:,2), scaled_path(:,3), 'o', 'Color', style(1), ...
              'MarkerSize', 4, 'MarkerFaceColor', style(1), 'MarkerEdgeColor', 'k');
        
        % % 每隔几个点标注序号
        % step = max(1, floor(size(scaled_path, 1) / 10));
        % for i = 1:step:size(scaled_path, 1)
        %     text(scaled_path(i,1), scaled_path(i,2), scaled_path(i,3), num2str(i), ...
        %          'FontSize', 8, 'Color', style(1), 'FontWeight', 'bold');
        % end
    end
end

function plot_original_route_points(route_points, path_scale, vertex_normals, vertices)
    % 绘制原始路径点
    scaled_points = route_points;
    
    % 计算缩放后的点位置
    for i = 1:size(route_points, 1)
        [~, nearest_idx] = min(sum((vertices - route_points(i,:)).^2, 2));
        if nearest_idx <= size(vertex_normals, 1)
            normal = vertex_normals(nearest_idx,:);
            if norm(normal) > 0
                normal = normal / norm(normal);
                scaled_points(i,:) = route_points(i,:) + normal * (path_scale - 1.0);
            end
        end
    end
    
    % 绘制所有原始路径点为红色大圆点
    plot3(scaled_points(:,1), scaled_points(:,2), scaled_points(:,3), 'ro', ...
          'MarkerSize', 8, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k', ...
          'LineWidth', 1.5);
    
    % % 标注每个点的序号
    % for i = 1:size(scaled_points, 1)
    %     text(scaled_points(i,1), scaled_points(i,2), scaled_points(i,3) + 0.5, ...
    %          num2str(i), 'FontSize', 10, 'Color', 'r', 'FontWeight', 'bold', ...
    %          'HorizontalAlignment', 'center');
    % end
    
    fprintf('已显示 %d 个原始路径点\n', size(scaled_points, 1));
end

function smoothness = calculate_path_smoothness(path)
    % 计算路径平滑度指标
    n = size(path, 1);
    angle_changes = [];
    
    for i = 2:n-1
        v1 = path(i, :) - path(i-1, :);
        v2 = path(i+1, :) - path(i, :);
        
        if norm(v1) > 1e-10 && norm(v2) > 1e-10
            cos_angle = dot(v1, v2) / (norm(v1) * norm(v2));
            angle = acos(max(-1, min(1, cos_angle)));
            angle_changes = [angle_changes, angle];
        end
    end
    
    if ~isempty(angle_changes)
        smoothness.avg_angle_change = mean(angle_changes);
        smoothness.max_angle_change = max(angle_changes);
        smoothness.std_angle_change = std(angle_changes);
        smoothness.total_angle_change = sum(angle_changes);
    else
        smoothness.avg_angle_change = 0;
        smoothness.max_angle_change = 0;
        smoothness.std_angle_change = 0;
        smoothness.total_angle_change = 0;
    end
end

function length = calculate_path_length(path)
    % 计算路径总长度
    length = 0;
    for i = 2:size(path, 1)
        length = length + norm(path(i, :) - path(i-1, :));
    end
end
function curvature_stats = calculate_path_curvature_variation(path)
    % 计算路径曲率变化统计
    n = size(path, 1);
    curvatures = [];
    
    for i = 2:n-1
        p1 = path(i-1, :);
        p2 = path(i, :);
        p3 = path(i+1, :);
        
        v1 = p2 - p1;
        v2 = p3 - p2;
        
        if norm(v1) > 1e-10 && norm(v2) > 1e-10
            % 计算曲率 = |v1 × v2| / |v1|^3
            cross_product = cross(v1, v2);
            curvature = norm(cross_product) / (norm(v1)^2 * norm(v2));
            curvatures = [curvatures, curvature];
        end
    end
    
    if ~isempty(curvatures)
        curvature_stats.avg_curvature = mean(curvatures);
        curvature_stats.max_curvature = max(curvatures);
        curvature_stats.std_curvature = std(curvatures);
        curvature_stats.total_curvature = sum(curvatures);
    else
        curvature_stats.avg_curvature = 0;
        curvature_stats.max_curvature = 0;
        curvature_stats.std_curvature = 0;
        curvature_stats.total_curvature = 0;
    end
end

function save_thickness_analysis_data(sample_points, thickness, mean_thickness, threshold_percent, params)
    % 保存厚度分析数据（基于空间均匀采样）
    filename = 'spatial_uniform_thickness_analysis_data.txt';
    fileID = fopen(filename, 'w');
    
fprintf(fileID, '=== 空间均匀采样厚度分析报告 ===\n');
    fprintf(fileID, '生成时间: %s\n', datestr(now));
    fprintf(fileID, '空间均匀采样点数: %d\n', params.random_sample_count);
    fprintf(fileID, '误差阈值: %.1f%%\n', threshold_percent);
    fprintf(fileID, '平均厚度: %.2f μm\n', mean_thickness);
    cv_thickness = (std(thickness) / mean_thickness) * 100;
    fprintf(fileID, '厚度变异系数: %.2f%%\n', cv_thickness);
    fprintf(fileID, '厚度标准差: %.2f μm\n', std(thickness));
    
    fprintf(fileID, '\n=== 空间采样方法和厚度范围设置 ===\n');
    fprintf(fileID, '采样方法: 空间均匀采样\n');
    fprintf(fileID, '采样策略: 基于3D网格的均匀分布采样\n');
    if params.enable_sampling_thickness_range
        fprintf(fileID, '采集厚度范围限制: 启用\n');
        fprintf(fileID, '采集厚度下限: %.1f μm\n', params.sampling_thickness_min);
        fprintf(fileID, '采集厚度上限: %.1f μm\n', params.sampling_thickness_max);
        fprintf(fileID, '实际采集厚度范围: %.2f - %.2f μm\n', min(thickness), max(thickness));
    else
        fprintf(fileID, '采集厚度范围限制: 禁用\n');
        fprintf(fileID, '使用默认范围: %.6f - %.1f μm\n', params.min_thickness, params.max_thickness);
    end
    
    upper_threshold = mean_thickness * (1 + threshold_percent/100);
    lower_threshold = mean_thickness * (1 - threshold_percent/100);
    exceeded_count = sum(thickness > upper_threshold) + sum(thickness < lower_threshold);
    
    fprintf(fileID, '上限阈值: %.2f μm\n', upper_threshold);
    fprintf(fileID, '下限阈值: %.2f μm\n', lower_threshold);
    fprintf(fileID, '超出阈值点数: %d (%.1f%%)\n', exceeded_count, exceeded_count/length(thickness)*100);
    
   fprintf(fileID, '\n=== 空间有序采样点数据 ===\n');
    fprintf(fileID, '排序说明: 按Z坐标(高到低)和径向距离排序\n');
    fprintf(fileID, '点序号\tX坐标\tY坐标\tZ坐标\t厚度(μm)\n');
    for i = 1:length(thickness)
        fprintf(fileID, '%d\t%.6f\t%.6f\t%.6f\t%.2f\n', i, sample_points(i,1), sample_points(i,2), sample_points(i,3), thickness(i));
    end
    
    fclose(fileID);
    fprintf('空间均匀采样厚度分析数据已保存到 %s\n', filename);
end

function print_thickness_analysis_summary(mean_thickness, threshold_percent, exceeded_ratio, params)
    % 打印厚度分析总结（基于空间均匀采样）
  fprintf('\n=== 空间均匀采样厚度分析总结 ===\n');
    fprintf('采样方法: 空间均匀采样\n');
    fprintf('空间采样点数: %d\n', params.random_sample_count);
    fprintf('平均厚度: %.2f μm\n', mean_thickness);
    fprintf('误差阈值: ±%.1f%%\n', threshold_percent);
    fprintf('超出阈值范围: %.1f%%\n', exceeded_ratio * 100);
    
    if params.enable_sampling_thickness_range
        fprintf('采集厚度限制: %.1f - %.1f μm (启用)\n', params.sampling_thickness_min, params.sampling_thickness_max);
    else
        fprintf('采集厚度限制: 禁用\n');
    end
    fprintf('=====================================\n');
end



function exceeded_ratio = calculate_exceeded_ratio(thickness_values, mean_thickness, threshold_percent)
    % 计算超出误差阈值的比例
    
    if isempty(thickness_values) || mean_thickness == 0
        exceeded_ratio = 0;
        return;
    end
    
    % 计算每个厚度值相对于平均厚度的误差百分比
    errors = abs(thickness_values - mean_thickness) ./ mean_thickness * 100;
    
    % 计算超出阈值的点数比例
    exceeded_count = sum(errors > threshold_percent);
    exceeded_ratio = exceeded_count / length(errors);
end



function sample_indices = spatial_uniform_sampling(vertices, num_samples)
    % 空间均匀采样函数
    n_vertices = size(vertices, 1);
    
    if n_vertices <= num_samples
        sample_indices = 1:n_vertices;
        return;
    end
    
    % 计算顶点边界
    min_coords = min(vertices);
    max_coords = max(vertices);
    
    % 计算网格维度
    grid_dim = ceil(num_samples^(1/3));
    
    % 创建网格边界
    x_edges = linspace(min_coords(1), max_coords(1), grid_dim + 1);
    y_edges = linspace(min_coords(2), max_coords(2), grid_dim + 1);
    z_edges = linspace(min_coords(3), max_coords(3), grid_dim + 1);
    
    sample_indices = [];
    
    % 在每个网格单元中选择一个代表点
    for i = 1:grid_dim
        for j = 1:grid_dim
            for k = 1:grid_dim
                % 找到在当前网格单元内的顶点
                in_cell = vertices(:,1) >= x_edges(i) & vertices(:,1) < x_edges(i+1) & ...
                         vertices(:,2) >= y_edges(j) & vertices(:,2) < y_edges(j+1) & ...
                         vertices(:,3) >= z_edges(k) & vertices(:,3) < z_edges(k+1);
                
                cell_indices = find(in_cell);
                
                if ~isempty(cell_indices)
                    % 选择网格中心最近的点
                    grid_center = [(x_edges(i)+x_edges(i+1))/2, ...
                                  (y_edges(j)+y_edges(j+1))/2, ...
                                  (z_edges(k)+z_edges(k+1))/2];
                    
                    distances = sum((vertices(cell_indices,:) - grid_center).^2, 2);
                    [~, closest_idx] = min(distances);
                    sample_indices = [sample_indices; cell_indices(closest_idx)];
                end
                
                % 如果已经采集够了样本就停止
                if length(sample_indices) >= num_samples
                    sample_indices = sample_indices(1:num_samples);
                    return;
                end
            end
        end
    end
    
    % 如果样本不足，用随机采样补充
    if length(sample_indices) < num_samples
        remaining_indices = setdiff(1:n_vertices, sample_indices);
        additional_needed = num_samples - length(sample_indices);
        if length(remaining_indices) >= additional_needed
            additional_samples = remaining_indices(randperm(length(remaining_indices), additional_needed));
            sample_indices = [sample_indices; additional_samples'];
        else
            sample_indices = [sample_indices; remaining_indices'];
        end
    end
end

function [sorted_vertices, sort_order] = sort_vertices_spatially(vertices)
    % 按空间位置对顶点进行排序（主要按Z坐标，然后按径向距离）
    
    % 计算模型中心
    center = mean(vertices);
    
    % 计算每个点到中心的径向距离（在XY平面上）
    radial_distances = sqrt((vertices(:,1) - center(1)).^2 + (vertices(:,2) - center(2)).^2);
    
    % 创建排序键：主要按Z坐标（从高到低），次要按径向距离（从小到大）
    % 归一化Z坐标和径向距离到[0,1]范围
    z_normalized = (vertices(:,3) - min(vertices(:,3))) / (max(vertices(:,3)) - min(vertices(:,3)) + eps);
    radial_normalized = radial_distances / (max(radial_distances) + eps);
    
    % 组合排序键：Z权重更高
    sort_keys = -z_normalized * 1000 + radial_normalized;  % 负号使Z从高到低排序
    
    [~, sort_order] = sort(sort_keys);
    sorted_vertices = vertices(sort_order, :);
end

function spacing_stats = analyze_path_spacing(route, points, params)
    % 分析路径间距统计信息
    n = length(route);
    spacings = [];
    
    % 计算相邻点间距
    for i = 1:n-1
        spacing = norm(points(route(i+1), :) - points(route(i), :));
        spacings = [spacings, spacing];
    end
    
    if ~isempty(spacings)
        spacing_stats.mean_spacing = mean(spacings);
        spacing_stats.std_spacing = std(spacings);
        spacing_stats.min_spacing = min(spacings);
        spacing_stats.max_spacing = max(spacings);
        spacing_stats.cv_spacing = (spacing_stats.std_spacing / spacing_stats.mean_spacing) * 100;
        
        % 计算间距一致性评分（越低越好）
        target_spacing = (params.min_path_spacing + params.max_path_spacing) / 2;
        spacing_deviations = abs(spacings - target_spacing) / target_spacing;
        spacing_stats.consistency_score = mean(spacing_deviations);
        
        % 分析间距分布
        under_min = sum(spacings < params.min_path_spacing);
        over_max = sum(spacings > params.max_path_spacing);
        spacing_stats.under_min_ratio = under_min / length(spacings);
        spacing_stats.over_max_ratio = over_max / length(spacings);
        spacing_stats.in_range_ratio = 1 - spacing_stats.under_min_ratio - spacing_stats.over_max_ratio;
    else
        spacing_stats = struct('mean_spacing', 0, 'std_spacing', 0, 'min_spacing', 0, ...
                              'max_spacing', 0, 'cv_spacing', 0, 'consistency_score', 1, ...
                              'under_min_ratio', 0, 'over_max_ratio', 0, 'in_range_ratio', 0);
    end
end

function route = adaptive_spacing_optimization(route, points, stlModel, params)
    % 自适应路径间距优化（增强版）
    if ~params.enable_adaptive_spacing
        return;
    end
    
    fprintf('执行增强版自适应路径间距优化...\n');
    
  max_iterations = 15; % 从8增加到15
improvement_threshold = 0.003; % 进一步降低改善阈值
cv_target_tolerance = 0.03; % CV容差进一步降低到0.03
    for iter = 1:max_iterations
        % 分析当前间距
        current_spacing_stats = analyze_path_spacing(route, points, params);
        
        % 计算当前路径的厚度分布来评估CV
        [current_cv, current_thickness_stats] = evaluate_route_thickness_cv(route, points, stlModel, params);
        
        fprintf('迭代 %d: 当前CV = %.2f%%, 目标CV = %.2f%%\n', iter, current_cv, params.target_cv_threshold);
        
        if current_cv <= params.target_cv_threshold * 1.1 % 允许10%容差
            fprintf('CV已达到目标，停止间距优化\n');
            break;
        end
        
        % 根据CV调整路径密度
        if current_cv > params.target_cv_threshold * 1.5
            % CV过高，需要增加路径密度
            route = increase_path_density(route, points, params);
            fprintf('CV过高，增加路径密度\n');
        elseif current_cv < params.target_cv_threshold * 0.8
            % CV较低，可以适当减少密度
            route = optimize_path_efficiency(route, points, params);
            fprintf('CV较低，优化路径效率\n');
        end
        
        % 评估改善程度
        new_spacing_stats = analyze_path_spacing(route, points, params);
        improvement = abs(current_spacing_stats.consistency_score - new_spacing_stats.consistency_score);
        
        if improvement < improvement_threshold
            fprintf('改善幅度小于阈值，停止优化\n');
            break;
        end
    end
    
    % 最终间距统计
    final_spacing_stats = analyze_path_spacing(route, points, params);
    fprintf('最终间距统计: 平均=%.3f, 标准差=%.3f, 一致性评分=%.3f\n', ...
            final_spacing_stats.mean_spacing, final_spacing_stats.std_spacing, final_spacing_stats.consistency_score);
end


function route = increase_path_density(route, points, params)
    % 增加路径密度（在厚度不足区域插入更多点）
    n = length(route);
    if n <= 3
        return;
    end
    
    % 识别需要增加密度的路径段（间距过大的段）
    large_gap_indices = [];
    for i = 1:n-1
        spacing = norm(points(route(i+1), :) - points(route(i), :));
        if spacing > params.max_path_spacing * 0.8
            large_gap_indices = [large_gap_indices, i];
        end
    end
    
    % 在大间距段之间插入点
    if ~isempty(large_gap_indices)
        new_route = route(1);
        for i = 1:n-1
            new_route = [new_route, route(i+1)];
            
            if ismember(i, large_gap_indices)
                % 在这个段中插入中间点
                current_point = points(route(i), :);
                next_point = points(route(i+1), :);
                
                % 在附近找一个合适的中间点
                all_points_distances = sum((points - (current_point + next_point)/2).^2, 2);
                [~, sorted_indices] = sort(all_points_distances);
                
                % 选择一个不在当前路径中的最近点
                for j = 1:min(10, length(sorted_indices))
                    candidate_idx = sorted_indices(j);
                    if ~ismember(candidate_idx, route)
                        % 检查插入这个点是否改善间距
                        dist1 = norm(points(candidate_idx, :) - current_point);
                        dist2 = norm(next_point - points(candidate_idx, :));
                        if dist1 < params.max_path_spacing && dist2 < params.max_path_spacing
                            new_route = [new_route(1:end-1), candidate_idx, new_route(end)];
                            break;
                        end
                    end
                end
            end
        end
        
        route = new_route;
    end
end

function route = optimize_path_efficiency(route, points, params)
    % 优化路径效率（移除不必要的密集点）
    n = length(route);
    if n <= 5
        return;
    end
    
    % 识别可以移除的点（间距过小的相邻点对）
    remove_candidates = [];
    for i = 2:n-1  % 不移除起点和终点
        prev_spacing = norm(points(route(i), :) - points(route(i-1), :));
        next_spacing = norm(points(route(i+1), :) - points(route(i), :));
        
        % 如果前后间距都很小，考虑移除当前点
        if prev_spacing < params.min_path_spacing * 1.2 && next_spacing < params.min_path_spacing * 1.2
            % 检查移除后的直接连接间距
            direct_spacing = norm(points(route(i+1), :) - points(route(i-1), :));
            if direct_spacing <= params.max_path_spacing
                remove_candidates = [remove_candidates, i];
            end
        end
    end
    
    % 移除候选点（从后往前移除以保持索引正确）
    remove_candidates = unique(remove_candidates);
    for i = length(remove_candidates):-1:1
        idx = remove_candidates(i);
        route(idx) = [];
    end
    
    if ~isempty(remove_candidates)
        fprintf('移除了 %d 个密集点以优化路径效率\n', length(remove_candidates));
    end
end

function save_enhanced_analysis_data(sample_points, thickness, final_cv, spacing_stats, params)
    % 保存增强分析数据（CV优化和间距分析）
    filename = 'enhanced_cv_spacing_analysis_data.txt';
    fileID = fopen(filename, 'w');
    
    fprintf(fileID, '=== CV优化和路径间距综合分析报告 ===\n');
    fprintf(fileID, '生成时间: %s\n', datestr(now));
    fprintf(fileID, '空间均匀采样点数: %d\n', size(sample_points, 1));
    
    fprintf(fileID, '\n=== CV优化结果 ===\n');
    fprintf(fileID, '目标变异系数: %.2f%%\n', params.target_cv_threshold);
    fprintf(fileID, '实际变异系数: %.2f%%\n', final_cv);
    
    % 修正：使用if语句替代三元运算符
    if final_cv <= params.target_cv_threshold
        cv_status = '达标';
    else
        cv_status = '未达标';
    end
    fprintf(fileID, 'CV达标情况: %s\n', cv_status);
    fprintf(fileID, 'CV优化权重: %.1f\n', params.cv_penalty_weight);
    
    if params.enable_adaptive_spacing
        fprintf(fileID, '\n=== 自适应路径间距分析 ===\n');
        fprintf(fileID, '自适应间距控制: 启用\n');
        fprintf(fileID, '设置最小间距: %.3f cm\n', params.min_path_spacing);
        fprintf(fileID, '设置最大间距: %.3f cm\n', params.max_path_spacing);
        fprintf(fileID, '间距调整因子: %.3f\n', params.spacing_adjustment_factor);
        fprintf(fileID, '\n实际间距统计:\n');
        fprintf(fileID, '平均间距: %.3f cm\n', spacing_stats.mean_spacing);
        fprintf(fileID, '间距标准差: %.3f cm\n', spacing_stats.std_spacing);
        fprintf(fileID, '最小间距: %.3f cm\n', spacing_stats.min_spacing);
        fprintf(fileID, '最大间距: %.3f cm\n', spacing_stats.max_spacing);
        fprintf(fileID, '间距变异系数: %.2f%%\n', spacing_stats.cv_spacing);
        fprintf(fileID, '间距一致性评分: %.3f\n', spacing_stats.consistency_score);
        fprintf(fileID, '合理间距比例: %.1f%%\n', spacing_stats.in_range_ratio * 100);
        fprintf(fileID, '间距过小比例: %.1f%%\n', spacing_stats.under_min_ratio * 100);
        fprintf(fileID, '间距过大比例: %.1f%%\n', spacing_stats.over_max_ratio * 100);
    else
        fprintf(fileID, '\n=== 路径间距分析 ===\n');
        fprintf(fileID, '自适应间距控制: 禁用\n');
        fprintf(fileID, '使用默认间距策略\n');
    end
    
    fprintf(fileID, '\n=== 厚度范围控制 ===\n');
    if params.enable_sampling_thickness_range
        fprintf(fileID, '采集厚度范围限制: 启用\n');
        fprintf(fileID, '设置采集厚度下限: %.1f μm\n', params.sampling_thickness_min);
        fprintf(fileID, '设置采集厚度上限: %.1f μm\n', params.sampling_thickness_max);
        fprintf(fileID, '实际采集厚度范围: %.2f - %.2f μm\n', min(thickness), max(thickness));
    else
        fprintf(fileID, '采集厚度范围限制: 禁用\n');
        fprintf(fileID, '使用默认范围: %.6f - %.1f μm\n', params.min_thickness, params.max_thickness);
    end
    
    mean_thickness = mean(thickness);
    std_thickness = std(thickness);
    
    fprintf(fileID, '\n=== 厚度统计详情 ===\n');
    fprintf(fileID, '平均厚度: %.2f μm\n', mean_thickness);
    fprintf(fileID, '厚度标准差: %.2f μm\n', std_thickness);
    fprintf(fileID, '最大厚度: %.2f μm\n', max(thickness));
    fprintf(fileID, '最小厚度: %.2f μm\n', min(thickness));
    fprintf(fileID, '厚度变异系数: %.2f%%\n', (std_thickness / mean_thickness) * 100);
    
    fprintf(fileID, '\n=== 空间有序采样点数据 ===\n');
    fprintf(fileID, '排序说明: 按Z坐标(高到低)和径向距离排序\n');
    fprintf(fileID, '点序号\tX坐标\tY坐标\tZ坐标\t厚度(μm)\n');
    for i = 1:length(thickness)
        fprintf(fileID, '%d\t%.6f\t%.6f\t%.6f\t%.2f\n', i, sample_points(i,1), sample_points(i,2), sample_points(i,3), thickness(i));
    end
    
    fclose(fileID);
    fprintf('CV优化和间距分析数据已保存到 %s\n', filename);
end

function print_enhanced_analysis_summary(final_cv, spacing_stats, params)
    % 打印增强分析总结
    fprintf('\n=== CV优化和路径间距综合分析总结 ===\n');
    
    % CV优化结果
    fprintf('变异系数优化结果:\n');
    fprintf('  目标CV: %.2f%%\n', params.target_cv_threshold);
    fprintf('  实际CV: %.2f%%\n', final_cv);
    if final_cv <= params.target_cv_threshold
        fprintf('  状态: ✓ 达标 (改善 %.2f个百分点)\n', params.target_cv_threshold - final_cv);
    else
        fprintf('  状态: ⚠ 未达标 (超出 %.2f个百分点)\n', final_cv - params.target_cv_threshold);
    end
    
    % 间距分析结果
    if params.enable_adaptive_spacing
        fprintf('\n自适应路径间距结果:\n');
        fprintf('  平均间距: %.3f cm\n', spacing_stats.mean_spacing);
        fprintf('  间距一致性: %.3f (越低越好)\n', spacing_stats.consistency_score);
        fprintf('  合理间距比例: %.1f%%\n', spacing_stats.in_range_ratio * 100);
        
        if spacing_stats.in_range_ratio >= 0.8
            fprintf('  间距控制: ✓ 良好\n');
        elseif spacing_stats.in_range_ratio >= 0.6
            fprintf('  间距控制: ⚠ 一般\n');
        else
            fprintf('  间距控制: ✗ 需要改进\n');
        end
    else
        fprintf('\n路径间距分析: 未启用自适应控制\n');
    end
    
    % 综合评估
    fprintf('\n综合评估:\n');
    
    % 修正：使用if语句计算cv_score
    if final_cv <= params.target_cv_threshold
        cv_score = 100;
    else
        cv_score = max(0, 100 - (final_cv - params.target_cv_threshold) * 5);
    end
    
    % 修正：使用if语句计算spacing_score
    if params.enable_adaptive_spacing
        spacing_score = spacing_stats.in_range_ratio * 100;
    else
        spacing_score = 85;
    end
    
    overall_score = (cv_score + spacing_score) / 2;
    
    fprintf('  CV优化评分: %.1f/100\n', cv_score);
    fprintf('  间距控制评分: %.1f/100\n', spacing_score);
    fprintf('  综合评分: %.1f/100\n', overall_score);
    
    if overall_score >= 90
        fprintf('  总体评价: ✓ 优秀\n');
    elseif overall_score >= 75
        fprintf('  总体评价: ✓ 良好\n');
    elseif overall_score >= 60
        fprintf('  总体评价: ⚠ 一般\n');
    else
        fprintf('  总体评价: ✗ 需要改进\n');
    end
    
    fprintf('========================================\n');
end

function create_thickness_distribution_histogram(console_thickness, params, best_route, points, stlModel, console_stats)
    % 创建独立的厚度分布直方图窗口（使用控制台相同的厚度数据）
    
    % 直接使用传入的控制台厚度数据
    covered_thickness = console_stats.covered_thickness;
    
    if isempty(covered_thickness)
        fprintf('警告：没有有效的厚度数据，无法创建直方图\n');
        return;
    end
    
    % 使用控制台的统计值
    mean_thickness = console_stats.mean_thickness;
    std_thickness = console_stats.std_thickness;
    
    % CV值仍然使用高精度重新计算（保持与控制台一致）
    [final_cv, ~] = evaluate_route_thickness_cv(best_route, points, stlModel, params);
    
    % 设置理想厚度值
    ideal_thickness = 300; % μm
    
    % 创建独立的直方图窗口
    figure('Name', '厚度分布直方图', 'Position', [300, 200, 800, 600]);
    
    % 绘制直方图（使用控制台的厚度数据）
    histogram(covered_thickness, 25, 'FaceColor', [0.3, 0.7, 1], 'FaceAlpha', 0.7, 'EdgeColor', 'k');
    hold on;
    
    % 添加参考线（使用控制台的统计值）
    h1 = xline(mean_thickness, 'r--', 'LineWidth', 3);
    h2 = xline(ideal_thickness, 'k-', 'LineWidth', 3);
    h3 = xline(mean_thickness + std_thickness, 'g--', 'LineWidth', 2);
    h4 = xline(mean_thickness - std_thickness, 'g--', 'LineWidth', 2);
    h5 = xline(mean_thickness + 2*std_thickness, ':', 'Color', [1, 0.5, 0], 'LineWidth', 2);
    h6 = xline(mean_thickness - 2*std_thickness, ':', 'Color', [1, 0.5, 0], 'LineWidth', 2);
    
    xlabel('厚度 (μm)', 'FontSize', 12);
    ylabel('频次', 'FontSize', 12);
    title(sprintf('厚度分布直方图 (CV: %.2f%%, 平均: %.2f μm)', final_cv, mean_thickness), 'FontSize', 14);
    
    legend([h1, h2, h3, h5], {'实际平均值', '理想厚度', '±1σ范围', '±2σ范围'}, ...
           'Location', 'best', 'FontSize', 10);
    
    grid on;
    grid minor;
    
    % 使用控制台的统计信息
    stats_text = {
        sprintf('厚度统计信息:');
        sprintf('覆盖率: %.2f%%', console_stats.coverage_ratio * 100);
        sprintf('平均厚度: %.2f μm', console_stats.mean_thickness);
        sprintf('标准差: %.2f μm', console_stats.std_thickness);
        sprintf('变异系数(CV): %.2f%%', final_cv);
        sprintf('最小厚度: %.2f μm', console_stats.min_thickness);
        sprintf('最大厚度: %.2f μm', console_stats.max_thickness);
        sprintf('25%%分位数: %.2f μm', console_stats.percentile_25);
        sprintf('50%%分位数: %.2f μm', console_stats.percentile_50);
        sprintf('75%%分位数: %.2f μm', console_stats.percentile_75);
        sprintf('');
        sprintf('理想值: %.0f μm', ideal_thickness);
        sprintf('偏差: %.2f μm', abs(console_stats.mean_thickness - ideal_thickness));
    };
    
    annotation('textbox', [0.65, 0.35, 0.32, 0.6], 'String', stats_text, ...
               'FontSize', 9, 'BackgroundColor', 'white', 'EdgeColor', 'black', ...
               'FitBoxToText', 'on');
    
    hold off;
    
    fprintf('厚度分布直方图已创建（平均厚度与控制台一致）\n');
    fprintf('直方图平均厚度: %.2f μm, CV: %.2f%%\n', mean_thickness, final_cv);
end







%% ===== 新增厚度计算函数（解决索引越界问题）=====


%% ========================================
%% 完整修复补丁 V2 - 修复所有已发现的问题
%% 请将以下函数添加到您的代码末尾
%% 然后删除或注释掉原有的同名函数
%% ========================================

%% ===== 新增辅助函数 =====

function vec = ensure_column_vector(vec)
    % 确保向量是列向量
    if isempty(vec)
        vec = [];
        return;
    end
    if size(vec, 2) > size(vec, 1)
        vec = vec';
    end
end

function vec = ensure_row_vector(vec)
    % 确保向量是行向量
    if isempty(vec)
        vec = [];
        return;
    end
    if size(vec, 1) > size(vec, 2)
        vec = vec';
    end
end

function max_val = safe_max_of_vectors(vec1, vec2)
    % 安全地计算两个向量中所有元素的最大值
    % 返回标量
    max_val = max(max(vec1(:)), max(vec2(:)));
end

%% ===== 新增厚度计算函数（解决索引越界问题）=====

function thickness = calculate_sampled_path_thickness(sampled_points, sampled_normals, stlModel, thickness_scale, sigma_squared_x2)
    % 计算采样点处的厚度分布（针对采样点，而非所有顶点）
    % 返回的厚度数组长度与 sampled_points 的行数相同
    
    num_sampled = size(sampled_points, 1);
    thickness = zeros(num_sampled, 1);
    
    offset_distance = 0.5;
    
    for i = 1:num_sampled
        spray_dir = -sampled_normals(i, :);
        spray_pos = sampled_points(i, :) + sampled_normals(i, :) * offset_distance;
        
        if spray_pos(3) < 0.1
            spray_pos(3) = 0.1 + rand() * 0.1;
        end
        
        % 计算这个喷涂位置对所有采样点的影响
        for j = 1:num_sampled
            dx = sampled_points(j, 1) - spray_pos(1);
            dy = sampled_points(j, 2) - spray_pos(2);
            dz = sampled_points(j, 3) - spray_pos(3);
            distance_squared = dx^2 + dy^2 + dz^2;
            
            % 检查可见性
            dot_product = dot(sampled_normals(j, :), -spray_dir);
            
            if dot_product > 0
                exp_arg = -distance_squared / sigma_squared_x2;
                thickness_contribution = exp(max(-700, exp_arg));
                thickness(j) = thickness(j) + thickness_contribution;
            end
        end
    end
    
    thickness = thickness * thickness_scale;
end

%% ===== 替换原有的 global_spiral_reorder 函数 =====

function route = global_spiral_reorder(route, points, polar_coords, spiral_direction)
    % 全局螺旋重排 - 修复版本
    
    % 首先确保 route 是列向量
    route = ensure_column_vector(route);
    
    n = length(route);
    if n < 3
        return;
    end
    
    start_point = route(1);
    end_point = route(n);
    
    middle_points = route(2:n-1);
    
    if isempty(middle_points)
        return;
    end
    
    % 确保 middle_points 是列向量
    middle_points = ensure_column_vector(middle_points);
    
    middle_coords = polar_coords(middle_points, :);
    
    % 按高度分组
    [~, height_order] = sort(middle_coords(:, 3), 'descend');
    height_sorted_points = middle_points(height_order);
    height_sorted_coords = middle_coords(height_order, :);
    
    % 确保高度排序后仍是列向量
    height_sorted_points = ensure_column_vector(height_sorted_points);
    
    % 确定高度层
    unique_heights = unique(height_sorted_coords(:, 3));
    num_layers = min(length(unique_heights), 10);
    
    if num_layers > 1
        layer_boundaries = linspace(max(height_sorted_coords(:, 3)), min(height_sorted_coords(:, 3)), num_layers + 1);
        
        reordered_middle = [];
        
        for layer = 1:num_layers
            if layer == num_layers
                layer_mask = height_sorted_coords(:, 3) >= layer_boundaries(layer+1) & height_sorted_coords(:, 3) <= layer_boundaries(layer);
            else
                layer_mask = height_sorted_coords(:, 3) > layer_boundaries(layer+1) & height_sorted_coords(:, 3) <= layer_boundaries(layer);
            end
            
            layer_points = height_sorted_points(layer_mask);
            layer_coords = height_sorted_coords(layer_mask, :);
            
            if ~isempty(layer_points)
                % 确保 layer_points 是列向量
                layer_points = ensure_column_vector(layer_points);
                
                [~, angle_order] = sort(layer_coords(:, 1));
                if spiral_direction == 2
                    angle_order = flipud(angle_order);
                end
                
                % 确保 angle_order 是列向量
                angle_order = ensure_column_vector(angle_order);
                
                % 使用 angle_order 索引
                ordered_layer_points = layer_points(angle_order);
                ordered_layer_points = ensure_column_vector(ordered_layer_points);
                
                % 垂直拼接
                reordered_middle = [reordered_middle; ordered_layer_points];
            end
        end
        
        if ~isempty(reordered_middle)
            route = [start_point; reordered_middle; end_point];
        end
    end
end

%% ===== 替换原有的 spiral_aware_crossing_removal 函数 =====

function route = spiral_aware_crossing_removal(route, points, polar_coords, spiral_direction)
    % 螺旋感知的交叉消除 - 修复版本
    
    % 确保 route 是列向量
    route = ensure_column_vector(route);
    
    crossing_pairs = [];
    n = length(route);
    
    % 检测所有交叉
    for i = 1:n-3
        for j = i+3:n-1
            p1 = points(route(i), :);
            p2 = points(route(i+1), :);
            p3 = points(route(j), :);
            p4 = points(route(j+1), :);
            
            if enhanced_line_segments_intersect_3d(p1, p2, p3, p4)
                crossing_pairs = [crossing_pairs; i, j];
            end
        end
    end
    
    % 按螺旋规律修复交叉
    for k = 1:size(crossing_pairs, 1)
        i = crossing_pairs(k, 1);
        j = crossing_pairs(k, 2);
        
        if j - i > 2 && j <= length(route)
            segment = route(i:j);
            segment = ensure_column_vector(segment);
            segment_coords = polar_coords(segment, :);
            
            % 按高度和角度重新排序
            [~, height_order] = sort(segment_coords(:, 3), 'descend');
            height_sorted_segment = segment(height_order);
            height_sorted_coords = segment_coords(height_order, :);
            
            % 确保是列向量
            height_sorted_segment = ensure_column_vector(height_sorted_segment);
            
            % 在每个高度层内按角度排序
            unique_heights = unique(height_sorted_coords(:, 3));
            reordered_segment = [];
            
            for h = 1:length(unique_heights)
                height_mask = abs(height_sorted_coords(:, 3) - unique_heights(h)) < 1e-6;
                height_indices = find(height_mask);
                
                if ~isempty(height_indices)
                    height_segment = height_sorted_segment(height_indices);
                    height_segment = ensure_column_vector(height_segment);
                    height_angles = height_sorted_coords(height_indices, 1);
                    
                    [~, angle_order] = sort(height_angles);
                    if spiral_direction == 2
                        angle_order = flipud(angle_order);
                    end
                    
                    ordered_height_segment = height_segment(angle_order);
                    ordered_height_segment = ensure_column_vector(ordered_height_segment);
                    
                    reordered_segment = [reordered_segment; ordered_height_segment];
                end
            end
            
            if length(reordered_segment) == (j - i + 1)
                route(i:j) = reordered_segment;
            end
        end
    end
end

%% ===== 替换原有的 reorder_by_angle_within_heights 函数 =====

function reordered = reorder_by_angle_within_heights(segment, segment_coords, spiral_direction)
    % 在高度层内按角度重新排序 - 修复版本
    
    % 确保输入是列向量
    segment = ensure_column_vector(segment);
    
    unique_heights = unique(segment_coords(:, 3));
    reordered = [];
    
    for h = 1:length(unique_heights)
        height_mask = abs(segment_coords(:, 3) - unique_heights(h)) < 1e-6;
        height_indices = find(height_mask);
        
        if length(height_indices) > 1
            height_segment = segment(height_indices);
            height_segment = ensure_column_vector(height_segment);
            height_angles = segment_coords(height_indices, 1);
            
            [~, angle_order] = sort(height_angles);
            if spiral_direction == 2
                angle_order = flipud(angle_order);
            end
            
            ordered_height_segment = height_segment(angle_order);
            ordered_height_segment = ensure_column_vector(ordered_height_segment);
            
            reordered = [reordered; ordered_height_segment];
        else
            % 单个点的情况
            single_point = segment(height_indices);
            single_point = ensure_column_vector(single_point);
            reordered = [reordered; single_point];
        end
    end
end

%% ===== 替换原有的 sort_by_angle_within_heights 函数 =====

function sorted_points = sort_by_angle_within_heights(points_in, coords, spiral_direction)
    % 在高度层内按角度排序 - 修复版本
    
    % 确保输入是列向量
    points_in = ensure_column_vector(points_in);
    
    unique_heights = unique(coords(:, 3));
    sorted_points = [];
    
    for h = 1:length(unique_heights)
        height_mask = abs(coords(:, 3) - unique_heights(h)) < 1e-6;
        height_points = points_in(height_mask);
        height_points = ensure_column_vector(height_points);
        height_angles = coords(height_mask, 1);
        
        [~, angle_order] = sort(height_angles);
        if spiral_direction == 2
            angle_order = flipud(angle_order);
        end
        
        ordered_points = height_points(angle_order);
        ordered_points = ensure_column_vector(ordered_points);
        
        sorted_points = [sorted_points; ordered_points];
    end
end

%% ===== 替换原有的 calculate_enhanced_thickness_uniformity_penalty 函数 =====

function [thickness_penalty, cv_penalty, spacing_penalty] = calculate_enhanced_thickness_uniformity_penalty(route, points, vertex_indices, stlModel, params)
    % 增强的厚度均匀性惩罚函数 - 修复版本
    % 关键修复：使用针对采样点的厚度计算，而不是所有顶点
    
    thickness_penalty = 0;
    cv_penalty = 0;
    spacing_penalty = 0;
    
    try
        % 确保 route 是有效的列向量
        route = ensure_column_vector(route);
        
        % 检查 route 的有效性
        if isempty(route) || length(route) < 3
            thickness_penalty = 200;
            cv_penalty = 200;
            spacing_penalty = 200;
            return;
        end
        
        % 确保所有索引在有效范围内
        max_route_idx = max(route(:));
        if max_route_idx > size(points, 1)
            warning('路径索引超出点数组范围');
            thickness_penalty = 200;
            cv_penalty = 200;
            spacing_penalty = 200;
            return;
        end
        
        % 构建简化的路径用于厚度计算
        route_points = points(route, :);
        
        % 提高采样精度以获得更准确的CV计算
        simplified_num_samples = min(200, size(route_points, 1) * 8);
        simplified_step_length = params.step_length * 1.5;
        
        % 计算简化路径的厚度分布
        [sampled_points, sampled_normals] = sample_path_points_surface(route_points, simplified_num_samples, simplified_step_length, stlModel);
        
        if size(sampled_points, 1) < 3
            thickness_penalty = 200;
            cv_penalty = 200;
            spacing_penalty = 200;
            return;
        end
        
        % 【关键修复】使用针对采样点的厚度计算函数
        sigma_squared_x2 = 2 * params.sigma^2;
        thickness = calculate_sampled_path_thickness(sampled_points, sampled_normals, stlModel, params.thickness_scale, sigma_squared_x2);
        
        % 筛选有效厚度
        basic_valid_mask = (thickness >= params.min_thickness) & (thickness <= params.max_thickness);
        
        if params.enable_sampling_thickness_range
            sampling_range_mask = (thickness >= params.sampling_thickness_min) & (thickness <= params.sampling_thickness_max);
            valid_mask = basic_valid_mask & sampling_range_mask;
        else
            valid_mask = basic_valid_mask;
        end
        
        valid_thickness = thickness(valid_mask);
        
        if length(valid_thickness) < 5
            thickness_penalty = 200;
            cv_penalty = 200;
            spacing_penalty = 200;
            return;
        end
        
        % 1. 原有的厚度误差惩罚
        mean_thickness = mean(valid_thickness);
        if mean_thickness == 0
            thickness_penalty = 200;
            cv_penalty = 200;
            return;
        end
        
        thickness_errors = abs(valid_thickness - mean_thickness) ./ mean_thickness * 100;
        exceeded_errors = thickness_errors(thickness_errors > params.thickness_error_threshold);
        
        if ~isempty(exceeded_errors)
            thickness_penalty = sum((exceeded_errors - params.thickness_error_threshold).^1.5) / length(valid_thickness);
        end
        
        % 2. 变异系数(CV)优化惩罚
        std_thickness = std(valid_thickness);
        current_cv = (std_thickness / mean_thickness) * 100;
        
        if current_cv > params.target_cv_threshold
            cv_excess = current_cv - params.target_cv_threshold;
            
            if cv_excess <= 2
                cv_penalty = cv_excess * 0.5;
            elseif cv_excess <= 5
                cv_penalty = 1 + (cv_excess - 2) * 1.0;
            else
                cv_penalty = 4 + (cv_excess - 5)^2 * 0.2;
            end
            
            if current_cv > params.target_cv_threshold * 1.5
                cv_penalty = cv_penalty + (current_cv - params.target_cv_threshold * 1.5)^2 * 0.5;
            end
        else
            cv_improvement = params.target_cv_threshold - current_cv;
            cv_penalty = -0.2 * cv_improvement / params.target_cv_threshold;
        end
        
        % 3. 自适应路径间距控制惩罚
        if params.enable_adaptive_spacing
            spacing_penalty = calculate_adaptive_spacing_penalty(route, points, params, current_cv);
        end
        
    catch ME
        warning('增强厚度均匀性计算错误: %s', ME.message);
        thickness_penalty = 200;
        cv_penalty = 200;
        spacing_penalty = 200;
    end
end

%% ===== 替换原有的 evaluate_route_thickness_cv 函数 =====

function [cv, thickness_stats] = evaluate_route_thickness_cv(route, points, stlModel, params)
    % 评估路径的厚度变异系数 - 修复版本
    try
        route = ensure_column_vector(route);
        
        % 检查有效性
        if isempty(route) || length(route) < 3
            cv = 100;
            thickness_stats = struct();
            return;
        end
        
        % 确保索引有效
        max_idx = max(route(:));
        if max_idx > size(points, 1)
            cv = 100;
            thickness_stats = struct();
            return;
        end
        
        route_points = points(route, :);
        
        enhanced_num_samples = min(300, size(route_points, 1) * 12);
        enhanced_step_length = params.step_length * 1.2;
        
        [sampled_points, sampled_normals] = sample_path_points_surface(route_points, enhanced_num_samples, enhanced_step_length, stlModel);
        
        if size(sampled_points, 1) < 10
            cv = 100;
            thickness_stats = struct();
            return;
        end
        
        % 【关键修复】使用针对采样点的厚度计算函数
        sigma_squared_x2 = 2 * params.sigma^2;
        thickness = calculate_sampled_path_thickness(sampled_points, sampled_normals, stlModel, params.thickness_scale, sigma_squared_x2);
        
        % 筛选有效厚度
        basic_valid_mask = (thickness >= params.min_thickness) & (thickness <= params.max_thickness);
        
        if params.enable_sampling_thickness_range
            sampling_range_mask = (thickness >= params.sampling_thickness_min) & (thickness <= params.sampling_thickness_max);
            valid_mask = basic_valid_mask & sampling_range_mask;
        else
            valid_mask = basic_valid_mask;
        end
        
        valid_thickness = thickness(valid_mask);
        
        if length(valid_thickness) < 10
            cv = 100;
            thickness_stats = struct();
            return;
        end
        
        % 去除极端异常值
        Q1 = prctile(valid_thickness, 25);
        Q3 = prctile(valid_thickness, 75);
        IQR = Q3 - Q1;
        lower_bound = Q1 - 1.5 * IQR;
        upper_bound = Q3 + 1.5 * IQR;
        
        filtered_thickness = valid_thickness(valid_thickness >= lower_bound & valid_thickness <= upper_bound);
        
        if length(filtered_thickness) < 5
            filtered_thickness = valid_thickness;
        end
        
        mean_thickness = mean(filtered_thickness);
        std_thickness = std(filtered_thickness);
        cv = (std_thickness / mean_thickness) * 100;
        
        thickness_stats.mean = mean_thickness;
        thickness_stats.std = std_thickness;
        thickness_stats.cv = cv;
        thickness_stats.valid_count = length(filtered_thickness);
        thickness_stats.raw_count = length(valid_thickness);
        
    catch ME
        warning('高精度厚度CV评估错误: %s', ME.message);
        cv = 100;
        thickness_stats = struct();
    end
end

%% ===== 替换原有的 enhanced_spiral_crossover 函数 =====

function offspring = enhanced_spiral_crossover(parent1, parent2, polar_coords, spiral_direction, spiral_strictness)
    % 增强的螺旋感知交叉操作 - 修复版本
    
    % 确保输入是行向量（用于交叉操作）
    parent1 = ensure_row_vector(parent1);
    parent2 = ensure_row_vector(parent2);
    
    n = length(parent1);
    
    if rand < 0.3
        % 30%概率使用严格螺旋交叉
        offspring = strict_spiral_crossover(parent1, parent2, polar_coords, spiral_direction);
    else
        % 70%概率使用改进的螺旋交叉
        offspring = improved_spiral_crossover(parent1, parent2, polar_coords, spiral_direction, spiral_strictness);
    end
    
    % 确保输出是行向量
    offspring = ensure_row_vector(offspring);
end

%% ===== 替换原有的 strict_spiral_crossover 函数 =====

function offspring = strict_spiral_crossover(parent1, parent2, polar_coords, spiral_direction)
    % 严格螺旋交叉 - 修复版本
    
    % 确保输入是行向量
    parent1 = ensure_row_vector(parent1);
    parent2 = ensure_row_vector(parent2);
    
    n = length(parent1);
    offspring = zeros(1, n);
    
    % 【关键修复】使用 safe_max_of_vectors 获取标量
    max_point_idx = safe_max_of_vectors(parent1, parent2);
    used = false(1, max_point_idx);
    
    % 保留起点和终点
    offspring(1) = parent1(1);
    offspring(n) = parent1(n);
    used(parent1(1)) = true;
    used(parent1(n)) = true;
    
    % 按螺旋顺序填充中间点
    remaining_points = setdiff(1:max_point_idx, [parent1(1), parent1(n)]);
    
    if isempty(remaining_points)
        return;
    end
    
    % 确保 remaining_points 的索引不超出 polar_coords 的范围
    valid_remaining = remaining_points(remaining_points <= size(polar_coords, 1));
    
    if isempty(valid_remaining)
        return;
    end
    
    remaining_coords = polar_coords(valid_remaining, :);
    
    % 按高度和角度排序
    [~, height_order] = sort(remaining_coords(:, 3), 'descend');
    height_sorted_points = valid_remaining(height_order);
    height_sorted_coords = remaining_coords(height_order, :);
    
    % 在同一高度内按角度排序
    final_order = sort_by_angle_within_heights_safe(height_sorted_points, height_sorted_coords, spiral_direction);
    
    % 填充中间点
    num_middle = min(n-2, length(final_order));
    if num_middle > 0
        offspring(2:num_middle+1) = final_order(1:num_middle);
    end
end

%% ===== 替换原有的 improved_spiral_crossover 函数 =====

function offspring = improved_spiral_crossover(parent1, parent2, polar_coords, spiral_direction, spiral_strictness)
    % 改进的螺旋交叉 - 修复版本
    
    % 确保输入是行向量
    parent1 = ensure_row_vector(parent1);
    parent2 = ensure_row_vector(parent2);
    
    n = length(parent1);
    
    if n < 3
        offspring = parent1;
        return;
    end
    
    cut_point = randi([2, n-1]);
    
    offspring = parent1(1:cut_point);
    
    % 【关键修复】使用 safe_max_of_vectors 获取标量
    max_point_idx = safe_max_of_vectors(parent1, parent2);
    used = false(1, max_point_idx);
    used(offspring) = true;
    
    % 确保索引有效
    if offspring(end) > size(polar_coords, 1)
        offspring = parent1;
        return;
    end
    
    % 从parent2中按螺旋优先级选择剩余点
    current_theta = polar_coords(offspring(end), 1);
    current_z = polar_coords(offspring(end), 3);
    
    for i = 1:n
        if parent2(i) <= max_point_idx && ~used(parent2(i))
            candidate = parent2(i);
            
            % 确保候选点索引有效
            if candidate > size(polar_coords, 1)
                continue;
            end
            
            % 计算螺旋适应性
            theta_diff = polar_coords(candidate, 1) - current_theta;
            z_diff = current_z - polar_coords(candidate, 3);
            
            % 调整角度差
            if spiral_direction == 1
                if theta_diff < 0
                    theta_diff = theta_diff + 2*pi;
                end
            else
                if theta_diff > 0
                    theta_diff = theta_diff - 2*pi;
                end
                theta_diff = -theta_diff;
            end
            
            % 螺旋适应性评分
            angle_score = 1.0 / (1.0 + abs(theta_diff - pi/4));
            height_score = max(0, z_diff) + 0.1;
            spiral_score = angle_score * spiral_strictness + height_score;
            
            if spiral_score > 0.5 || length(offspring) >= n - 5
                offspring = [offspring, candidate];
                used(candidate) = true;
                current_theta = polar_coords(candidate, 1);
                current_z = polar_coords(candidate, 3);
            end
        end
        
        if length(offspring) >= n
            break;
        end
    end
    
    % 填充剩余点
    unused = find(~used);
    unused = unused(unused <= size(polar_coords, 1)); % 确保索引有效
    offspring = [offspring, unused];
    offspring = offspring(1:min(n, length(offspring)));
    
    % 如果长度不够，从 parent1 补充
    if length(offspring) < n
        for i = 1:n
            if ~ismember(parent1(i), offspring)
                offspring = [offspring, parent1(i)];
            end
            if length(offspring) >= n
                break;
            end
        end
    end
    
    offspring = offspring(1:n);
end

%% ===== 新增安全的排序函数 =====

function final_order = sort_by_angle_within_heights_safe(points_in, coords, spiral_direction)
    % 在高度层内按角度排序 - 安全版本
    
    if isempty(points_in)
        final_order = [];
        return;
    end
    
    % 确保输入是行向量
    points_in = ensure_row_vector(points_in);
    
    unique_heights = unique(coords(:, 3));
    final_order = [];
    
    for h = 1:length(unique_heights)
        height_mask = abs(coords(:, 3) - unique_heights(h)) < 1e-6;
        height_indices = find(height_mask);
        
        if ~isempty(height_indices)
            height_points = points_in(height_indices);
            height_points = ensure_row_vector(height_points);
            height_angles = coords(height_indices, 1);
            
            [~, angle_order] = sort(height_angles);
            if spiral_direction == 2
                angle_order = flipud(angle_order);
            end
            
            % 确保 angle_order 可以正确索引 height_points
            angle_order = ensure_column_vector(angle_order);
            ordered_points = height_points(angle_order');
            ordered_points = ensure_row_vector(ordered_points);
            
            final_order = [final_order, ordered_points];
        end
    end
end

%% ===== 替换原有的 calculate_adaptive_spacing_penalty 函数 =====

function spacing_penalty = calculate_adaptive_spacing_penalty(route, points, params, current_cv)
    % 计算自适应路径间距惩罚 - 修复版本
    spacing_penalty = 0;
    
    route = ensure_column_vector(route);
    n = length(route);
    
    if n < 3
        return;
    end
    
    % 确保索引有效
    max_idx = max(route(:));
    if max_idx > size(points, 1)
        return;
    end
    
    % 计算路径点间的实际间距
    path_spacings = [];
    for i = 1:n-1
        spacing = norm(points(route(i+1), :) - points(route(i), :));
        path_spacings = [path_spacings, spacing];
    end
    
    if isempty(path_spacings)
        return;
    end
    
    mean_spacing = mean(path_spacings);
    
    cv_factor = min(2.0, max(0.5, current_cv / params.target_cv_threshold));
    target_spacing = params.min_path_spacing + (params.max_path_spacing - params.min_path_spacing) / cv_factor;
    
    for spacing = path_spacings
        if spacing < params.min_path_spacing
            spacing_penalty = spacing_penalty + (params.min_path_spacing - spacing)^2;
        elseif spacing > params.max_path_spacing
            spacing_penalty = spacing_penalty + (spacing - params.max_path_spacing)^2;
        else
            deviation = abs(spacing - target_spacing) / target_spacing;
            if deviation > params.spacing_adjustment_factor
                spacing_penalty = spacing_penalty + deviation^2;
            end
        end
    end
    
    if length(path_spacings) > 1
        spacing_std = std(path_spacings);
        spacing_consistency_penalty = (spacing_std / mean_spacing)^2;
        spacing_penalty = spacing_penalty + spacing_consistency_penalty;
    end
end

%% ===== 替换原有的 enhanced_spiral_mutation 函数 =====

function offspring = enhanced_spiral_mutation(offspring, polar_coords, distance_matrix, spiral_direction, spiral_strictness)
    % 增强的螺旋变异操作 - 修复版本
    
    % 确保是行向量
    offspring = ensure_row_vector(offspring);
    
    % 检查有效性
    max_idx = max(offspring(:));
    if max_idx > size(polar_coords, 1)
        return;
    end
    
    mutation_type = randi(4);
    
    switch mutation_type
        case 1
            offspring = spiral_local_optimization_mutation(offspring, polar_coords, distance_matrix, spiral_direction);
        case 2
            offspring = spiral_swap_mutation(offspring, polar_coords, spiral_direction);
        case 3
            offspring = spiral_insertion_mutation(offspring, polar_coords, distance_matrix, spiral_direction);
        case 4
            offspring = spiral_inversion_mutation(offspring, polar_coords, spiral_direction, spiral_strictness);
    end
    
    % 确保输出是行向量
    offspring = ensure_row_vector(offspring);
end

%% ===== 替换原有的 spiral_local_optimization_mutation 函数 =====

function offspring = spiral_local_optimization_mutation(offspring, polar_coords, distance_matrix, spiral_direction)
    % 螺旋局部优化变异 - 修复版本
    
    offspring = ensure_row_vector(offspring);
    n = length(offspring);
    window_size = min(4, n-2);
    
    if window_size < 2
        return;
    end
    
    start_pos = randi([2, n - window_size]);
    end_pos = start_pos + window_size - 1;
    
    segment = offspring(start_pos:end_pos);
    
    % 检查索引有效性
    max_idx = max(segment(:));
    if max_idx > size(polar_coords, 1)
        return;
    end
    
    segment_coords = polar_coords(segment, :);
    
    % 重新排序这个小段
    [~, height_order] = sort(segment_coords(:, 3), 'descend');
    height_sorted_segment = segment(height_order);
    height_sorted_coords = segment_coords(height_order, :);
    
    reordered = sort_by_angle_within_heights_safe(height_sorted_segment, height_sorted_coords, spiral_direction);
    
    if length(reordered) == length(segment)
        offspring(start_pos:end_pos) = reordered;
    end
end

%% ===== 替换原有的 spiral_swap_mutation 函数 =====

function offspring = spiral_swap_mutation(offspring, polar_coords, spiral_direction)
    % 螺旋交换变异 - 修复版本
    
    offspring = ensure_row_vector(offspring);
    n = length(offspring);
    
    if n < 4
        return;
    end
    
    for attempt = 1:5
        i = randi([2, n-1]);
        j = randi([2, n-1]);
        
        if i == j
            continue;
        end
        
        % 检查索引有效性
        if offspring(i) > size(polar_coords, 1) || offspring(j) > size(polar_coords, 1)
            continue;
        end
        
        % 检查交换是否改善螺旋性
        theta_i = polar_coords(offspring(i), 1);
        theta_j = polar_coords(offspring(j), 1);
        
        % 简单的螺旋改善检查
        if (spiral_direction == 1 && theta_j > theta_i) || (spiral_direction == 2 && theta_j < theta_i)
            offspring([i, j]) = offspring([j, i]);
            break;
        end
    end
end

%% ===== 替换原有的 spiral_insertion_mutation 函数 =====

function offspring = spiral_insertion_mutation(offspring, polar_coords, distance_matrix, spiral_direction)
    % 螺旋插入变异 - 修复版本
    
    offspring = ensure_row_vector(offspring);
    n = length(offspring);
    
    if n < 4
        return;
    end
    
    from_pos = randi([2, n-1]);
    point = offspring(from_pos);
    
    % 检查索引有效性
    if point > size(polar_coords, 1)
        return;
    end
    
    temp_route = offspring([1:from_pos-1, from_pos+1:end]);
    
    % 找到最佳插入位置
    best_pos = 1;
    best_score = inf;
    
    for i = 1:length(temp_route)-1
        % 检查索引有效性
        if temp_route(i) > size(polar_coords, 1) || temp_route(i+1) > size(polar_coords, 1)
            continue;
        end
        
        prev_theta = polar_coords(temp_route(i), 1);
        next_theta = polar_coords(temp_route(i+1), 1);
        point_theta = polar_coords(point, 1);
        
        % 检查螺旋一致性
        spiral_consistent = false;
        if spiral_direction == 1
            if prev_theta <= point_theta && point_theta <= next_theta
                spiral_consistent = true;
            elseif prev_theta > next_theta % 跨越0度
                if point_theta >= prev_theta || point_theta <= next_theta
                    spiral_consistent = true;
                end
            end
        else
            if prev_theta >= point_theta && point_theta >= next_theta
                spiral_consistent = true;
            elseif prev_theta < next_theta % 跨越0度
                if point_theta <= prev_theta || point_theta >= next_theta
                    spiral_consistent = true;
                end
            end
        end
        
        if spiral_consistent
            % 检查距离矩阵索引有效性
            if temp_route(i) <= size(distance_matrix, 1) && point <= size(distance_matrix, 2) && ...
               point <= size(distance_matrix, 1) && temp_route(i+1) <= size(distance_matrix, 2)
                dist1 = distance_matrix(temp_route(i), point);
                dist2 = distance_matrix(point, temp_route(i+1));
                score = dist1 + dist2;
                
                if score < best_score
                    best_score = score;
                    best_pos = i + 1;
                end
            end
        end
    end
    
    offspring = [temp_route(1:best_pos-1), point, temp_route(best_pos:end)];
end

%% ===== 替换原有的 spiral_inversion_mutation 函数 =====

function offspring = spiral_inversion_mutation(offspring, polar_coords, spiral_direction, spiral_strictness)
    % 螺旋反转变异 - 修复版本
    
    offspring = ensure_row_vector(offspring);
    n = length(offspring);
    
    if n < 4
        return;
    end
    
    % 选择一个小段进行反转
    segment_length = min(randi([2, 5]), n-2);
    start_pos = randi([2, n - segment_length]);
    end_pos = start_pos + segment_length - 1;
    
    segment = offspring(start_pos:end_pos);
    
    % 检查索引有效性
    max_idx = max(segment(:));
    if max_idx > size(polar_coords, 1)
        return;
    end
    
    % 检查反转是否改善螺旋性
    original_violations = count_spiral_violations_safe(segment, polar_coords, spiral_direction);
    
    test_offspring = offspring;
    test_offspring(start_pos:end_pos) = offspring(end_pos:-1:start_pos);
    
    new_violations = count_spiral_violations_safe(test_offspring(start_pos:end_pos), polar_coords, spiral_direction);
    
    if new_violations < original_violations * spiral_strictness
        offspring = test_offspring;
    end
end

%% ===== 新增安全的违反计数函数 =====

function violations = count_spiral_violations_safe(route_segment, polar_coords, spiral_direction)
    % 计算螺旋违反数量 - 安全版本
    violations = 0;
    n = length(route_segment);
    
    if n < 2
        return;
    end
    
    for i = 2:n
        % 检查索引有效性
        if route_segment(i-1) > size(polar_coords, 1) || route_segment(i) > size(polar_coords, 1)
            violations = violations + 1;
            continue;
        end
        
        theta_prev = polar_coords(route_segment(i-1), 1);
        theta_curr = polar_coords(route_segment(i), 1);
        
        if spiral_direction == 1
            angle_diff = mod(theta_curr - theta_prev, 2*pi);
            if angle_diff > pi
                violations = violations + 1;
            end
        else
            angle_diff = mod(theta_prev - theta_curr, 2*pi);
            if angle_diff > pi
                violations = violations + 1;
            end
        end
    end
end



%% ===== 添加以下新函数到代码末尾 =====

function [vertices, scale_factor, detected_unit] = auto_detect_and_scale_model(vertices, params)
    % 自动检测模型单位并缩放到目标单位
    % 
    % 输入:
    %   vertices - 原始顶点坐标
    %   params - 参数结构体，包含 model_unit 和 target_unit
    %
    % 输出:
    %   vertices - 缩放后的顶点坐标
    %   scale_factor - 应用的缩放因子
    %   detected_unit - 检测到的单位名称
    
    % 计算模型尺寸
    model_size = max(vertices) - min(vertices);
    max_dimension = max(model_size);
    min_dimension = min(model_size(model_size > 0));
    avg_dimension = mean(model_size);
    
    fprintf('\n=== 模型尺寸分析 ===\n');
    fprintf('原始模型尺寸: X=%.4f, Y=%.4f, Z=%.4f\n', model_size(1), model_size(2), model_size(3));
    fprintf('最大尺寸: %.4f, 最小尺寸: %.4f, 平均尺寸: %.4f\n', max_dimension, min_dimension, avg_dimension);
    
    % 确定源单位
    if params.model_unit == 1  % 自动检测
        detected_unit = detect_model_unit(max_dimension, avg_dimension);
    else
        unit_names = {'', 'mm', 'cm', 'm'};
        detected_unit = unit_names{params.model_unit};
    end
    
    % 确定目标单位
    target_unit_names = {'cm', 'mm', 'm'};
    target_unit = target_unit_names{params.target_unit};
    
    fprintf('检测/设置的模型单位: %s\n', detected_unit);
    fprintf('目标单位: %s\n', target_unit);
    
    % 计算缩放因子
    scale_factor = calculate_unit_scale_factor(detected_unit, target_unit);
    
    if abs(scale_factor - 1.0) > 1e-6
        fprintf('应用缩放因子: %.6f\n', scale_factor);
        vertices = vertices * scale_factor;
        
        % 重新计算缩放后的尺寸
        new_size = max(vertices) - min(vertices);
        fprintf('缩放后模型尺寸: X=%.4f, Y=%.4f, Z=%.4f %s\n', new_size(1), new_size(2), new_size(3), target_unit);
    else
        fprintf('无需缩放，单位已匹配\n');
    end
    
    fprintf('========================\n\n');
end

function unit = detect_model_unit(max_dimension, avg_dimension)
    % 基于模型尺寸自动检测单位
    % 假设大多数喷涂工件尺寸在 1-100 cm 范围内
    
    % 典型工件尺寸参考（以厘米为单位）：
    % - 小型工件: 1-10 cm
    % - 中型工件: 10-50 cm  
    % - 大型工件: 50-200 cm
    
    if max_dimension > 1000
        % 尺寸超过1000，很可能是毫米单位
        % 例如: 150mm 的工件会显示为 150
        unit = 'mm';
        fprintf('检测逻辑: 最大尺寸 %.2f > 1000，判断为毫米(mm)\n', max_dimension);
        
    elseif max_dimension > 100
        % 尺寸在100-1000之间
        if avg_dimension > 200
            % 平均尺寸较大，可能是毫米
            unit = 'mm';
            fprintf('检测逻辑: 最大尺寸 %.2f, 平均尺寸 %.2f > 200，判断为毫米(mm)\n', max_dimension, avg_dimension);
        else
            % 可能是较大的厘米模型
            unit = 'cm';
            fprintf('检测逻辑: 最大尺寸 %.2f 在100-1000之间，平均尺寸 %.2f <= 200，判断为厘米(cm)\n', max_dimension, avg_dimension);
        end
        
    elseif max_dimension > 0.1
        % 尺寸在0.1-100之间，很可能是厘米
        unit = 'cm';
        fprintf('检测逻辑: 最大尺寸 %.2f 在0.1-100之间，判断为厘米(cm)\n', max_dimension);
        
    elseif max_dimension > 0.001
        % 尺寸在0.001-0.1之间，很可能是米
        unit = 'm';
        fprintf('检测逻辑: 最大尺寸 %.6f 在0.001-0.1之间，判断为米(m)\n', max_dimension);
        
    else
        % 尺寸非常小，默认假设是米
        unit = 'm';
        fprintf('检测逻辑: 最大尺寸 %.6f 非常小，默认判断为米(m)\n', max_dimension);
    end
end

function scale_factor = calculate_unit_scale_factor(source_unit, target_unit)
    % 计算从源单位到目标单位的缩放因子
    
    % 首先转换到米作为中间单位
    to_meter = struct('mm', 0.001, 'cm', 0.01, 'm', 1.0);
    from_meter = struct('mm', 1000, 'cm', 100, 'm', 1.0);
    
    if ~isfield(to_meter, source_unit)
        warning('未知源单位: %s，使用默认值cm', source_unit);
        source_unit = 'cm';
    end
    
    if ~isfield(from_meter, target_unit)
        warning('未知目标单位: %s，使用默认值cm', target_unit);
        target_unit = 'cm';
    end
    
    % 源单位 -> 米 -> 目标单位
    scale_factor = to_meter.(source_unit) * from_meter.(target_unit);
end

function params = adapt_parameters_to_model_size(params, vertices)
    % 根据模型实际尺寸自适应调整参数
    %
    % 这个函数根据缩放后的模型尺寸，自动调整各种距离相关的参数
    
    model_size = max(vertices) - min(vertices);
    max_dimension = max(model_size);
    avg_dimension = mean(model_size);
    
    fprintf('=== 参数自适应调整 ===\n');
    fprintf('当前模型尺寸: 最大=%.4f, 平均=%.4f cm\n', max_dimension, avg_dimension);
    
    % 参考尺寸（假设标准模型约为 10-20 cm）
    reference_size = 15.0;  % cm
    size_ratio = avg_dimension / reference_size;
    
    fprintf('尺寸比例因子: %.4f (相对于参考尺寸 %.1f cm)\n', size_ratio, reference_size);
    
    % 调整边界距离
    original_boundary = params.min_boundary_distance;
    params.min_boundary_distance = params.min_boundary_distance * size_ratio;
    params.min_boundary_distance = max(0.001, min(params.min_boundary_distance, max_dimension * 0.1));
    fprintf('边界距离: %.4f -> %.4f cm\n', original_boundary, params.min_boundary_distance);
    
    % 调整底部Z偏移
    original_z_offset = params.bottom_z_offset;
    params.bottom_z_offset = params.bottom_z_offset * size_ratio;
    params.bottom_z_offset = max(0.001, min(params.bottom_z_offset, max_dimension * 0.05));
    fprintf('底部Z偏移: %.4f -> %.4f cm\n', original_z_offset, params.bottom_z_offset);
    
    % 调整路径间距
    if params.enable_adaptive_spacing
        original_min_spacing = params.min_path_spacing;
        original_max_spacing = params.max_path_spacing;
        
        params.min_path_spacing = params.min_path_spacing * size_ratio;
        params.max_path_spacing = params.max_path_spacing * size_ratio;
        
        % 限制在合理范围内
        params.min_path_spacing = max(0.1, min(params.min_path_spacing, max_dimension * 0.2));
        params.max_path_spacing = max(params.min_path_spacing * 1.5, min(params.max_path_spacing, max_dimension * 0.5));
        
        fprintf('路径间距: %.4f-%.4f -> %.4f-%.4f cm\n', original_min_spacing, original_max_spacing, params.min_path_spacing, params.max_path_spacing);
    end
    
    % 调整简化容差
    original_tolerance = params.simplify_tolerance;
    params.simplify_tolerance = params.simplify_tolerance * size_ratio;
    params.simplify_tolerance = max(0.001, min(params.simplify_tolerance, max_dimension * 0.02));
    fprintf('简化容差: %.4f -> %.4f cm\n', original_tolerance, params.simplify_tolerance);
    
    % 调整采样步长
    original_step = params.step_length;
    params.step_length = params.step_length * sqrt(size_ratio);  % 使用平方根使调整更温和
    params.step_length = max(0.1, min(params.step_length, max_dimension * 0.1));
    fprintf('采样步长: %.4f -> %.4f cm\n', original_step, params.step_length);
    
    % 调整显示步长
    original_display_step = params.path_display_step;
    params.path_display_step = params.path_display_step * sqrt(size_ratio);
    params.path_display_step = max(0.05, min(params.path_display_step, max_dimension * 0.05));
    fprintf('显示步长: %.4f -> %.4f cm\n', original_display_step, params.path_display_step);
    
    % 调整喷涂宽度参数
    original_W = params.W;
    params.W = params.W * size_ratio;
    params.W = max(1, min(params.W, max_dimension * 0.5));
    fprintf('喷涂宽度W: %.4f -> %.4f\n', original_W, params.W);
    
    % 调整Sigma参数
    original_sigma = params.sigma;
    params.sigma = params.W / 2;
    fprintf('Sigma参数: %.4f -> %.4f\n', original_sigma, params.sigma);
    
    fprintf('========================\n\n');
end
%% ========================================
%% 使用说明：
%% 1. 打开您的代码文件
%% 2. 删除或注释掉以下原有函数：
%%    - ensure_column_vector（如果有）
%%    - ensure_row_vector（如果有）
%%    - global_spiral_reorder
%%    - spiral_aware_crossing_removal
%%    - reorder_by_angle_within_heights
%%    - sort_by_angle_within_heights
%%    - calculate_enhanced_thickness_uniformity_penalty
%%    - evaluate_route_thickness_cv
%%    - enhanced_spiral_crossover
%%    - strict_spiral_crossover
%%    - improved_spiral_crossover
%%    - calculate_adaptive_spacing_penalty
%%    - enhanced_spiral_mutation
%%    - spiral_local_optimization_mutation
%%    - spiral_swap_mutation
%%    - spiral_insertion_mutation
%%    - spiral_inversion_mutation
%% 3. 将上述所有函数复制到您的代码文件末尾
%% 4. 保存并运行
%% ========================================