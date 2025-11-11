% Signal Detection in the Presence of Noise
%
% This demo illustrates how noise with different characteristics
% affects the detection of a binary signal corrupted by additive noise.
% Noise types are: Uniform and Gaussian Random variables.
%
% To run, type sig_det from a Matlab prompt

% this function is optimized for Matlab v. 5.0+

% Written by Elisa H. Barney Smith
% April 1997
% Updated: Sept 2009
% Updated: November 2016, added conditional data ponts display to Figure 3 
% Verified this works under Matlab version 8.5.0.197613 (R2015a)
%
% Originally written for
% MATHEMATICS AND ITS APPLICATIONS IN SCIENCE AND ENGINEERING:
%	BUILDING THE LINK

function sig_det(option)

if nargin >=1,

% =======================================
%            CREATE SIGNAL 
% =======================================
if strcmp(option, 'create_signal') == 1,
    % simulate additive noise on a binary channel
    %
    % Input parameters:
    % 	amt0	- probability that signal is a 0 (low_val)
    % 	mu	- mean of additive noise
    % 	sigma	- standard deviation of additive Gaussian noise
    % 	thr	- threshold where to clean up corrupted data
    en_a = getappdata(0,'en_a');
    en_b = getappdata(0,'en_b');
    en_m = getappdata(0,'en_m');
    en_s = getappdata(0,'en_s');
    en_l = getappdata(0,'en_l');
    en_h = getappdata(0,'en_h');
    apriori_cur = getappdata(0,'apriori_cur');
    thresh_cur = getappdata(0,'thresh_cur');
    x_but = getappdata(0,'x_but');
    en_n_pts = getappdata(0,'en_n_pts');

    figure(2)

    % amount of signal that is low_val:
    amt0 = str2double(get(apriori_cur, 'string'));
    % threshold for correction:
    thr = str2double(get(thresh_cur, 'string'));

    low_val = str2double(get(en_l, 'string'));
    high_val = str2double(get(en_h, 'string'));
    n_pts = round(str2double(get(en_n_pts,'string')));

    % make binary signal
    h(1)=subplot(311);
    sig1 = rand(1,n_pts);
    sig1(sig1>amt0) = ones(size(find(sig1>amt0)));
    sig1(sig1<=amt0) = zeros(size(find(sig1<=amt0)));
    sig1=sig1*(high_val-low_val)+low_val;
    [xx1, yy1]=stairs(sig1);

    % color tops & bottoms
    locs0 = find(sig1==low_val);
    if ~isempty(locs0)
       locs0=locs0'*[1 1] +1;% +1 is due to difference between Matlab v4.x and v 5.0
       locs0(:,2) = locs0(:,2)-1;
    end;
    locs1 = find(sig1==high_val);
    if ~isempty(locs1)
       locs1=locs1'*[1 1] +1;% +1 is due to difference between Matlab v4.x and v 5.0
       locs1(:,2) = locs1(:,2)-1;
    end;
    plot(xx1-1,yy1,'k', ...
	    locs0'-1,  low_val*ones(size(locs0')),'m', ...
	    locs1'-1, high_val*ones(size(locs1')),'b');
    axis([0 n_pts low_val-0.1*(high_val-low_val) high_val+0.1*(high_val-low_val)])
    title('Binary data signal: x(t_i)');

    % -------------------------
    % add noise to the signal
    % -------------------------
    % -------------------------
    % get noise parameters
    % -------------------------
    if (get(x_but(2), 'Value') == 1) % Uniform
        noise=rand(size(sig1));
        a=str2double(get(en_a, 'String'));
        b=str2double(get(en_b, 'String'));
        noise = noise*(b-a)+a;
        % noise_str = ['Uniform[' num2str(a) ',' num2str(b) '] Noise'];
    elseif (get(x_but(3), 'Value') == 1) % Gaussian
        noise=randn(size(sig1));
        m=str2double(get(en_m, 'String'));
        s=str2double(get(en_s, 'String'));
        noise = noise*s+m;
        % noise_str = ['Normal[' num2str(m) ',' num2str(s) '] Noise'];
    else
        noise=zeros(size(sig1));
        % noise_str = ['No Noise'];
    end
    sig2=sig1+noise;
    setappdata(0,'sig1', sig1);
    setappdata(0,'sig2', sig2);

    h(2)=subplot(312);
    [xx2, yy2]=stairs([sig2 0.5]);
    plot(xx2-1, yy2, 'k', [0 n_pts], [thr thr], 'r--' );
    title('Binary data signal corrupted by noise: y(t_i)=x(t_i)+n(t_i)');
    ln=min(floor(min(sig2)), low_val-0.1*(high_val-low_val));
    hn=max(ceil(max(sig2)), high_val+0.1*(high_val-low_val));
    axis([0 n_pts ln hn ]);

    h(3)=subplot(313);

    sig3 = sig2;
    sig3(sig2>thr) = ones(size(find(sig2>thr)));
    sig3(sig2<=thr) = zeros(size(find(sig2<=thr)));
    sig3=sig3*(high_val-low_val)+low_val;
    error = abs(sig3-sig1);
    error1 = sum(sig3>sig1);
    error2 = sum(sig3<sig1);

    locs = find(error~=0);
    n_err = length(locs);
    if ~isempty(locs)
       locs=locs'*[1 1]+1;% +1 is due to difference between Matlab v4.x and v 5.0
       locs(:,2) = locs(:,2)-1;
    end;
    [xx1, yy1]=stairs([sig1 0.5]);
    [xx2, yy2]=stairs([sig3 0.5]);
    if ~isempty(locs)
       plot(xx1-1, yy1, 'g', xx2-1, yy2, 'k', ...
		locs'-1, ((low_val+high_val)/2)*ones(size(locs')),'r');
    else
       plot(xx1-1, yy1, 'g', xx2-1, yy2, 'k')
    end;
    title('Corrected noisy signal, z(t_i), (black) and original signal, x(t_i), (green)');
    axis([0 n_pts low_val-0.1*(high_val-low_val) high_val+0.1*(high_val-low_val)])

    set(h,'xtick', []);
    h2=get(h(3),'children');
    for ii=1:length(h2),
      if (get(h2(ii),'color') == [1 0 0])
         set(h2(ii),'linewidth', 3);
      end
    end

    xlabel([num2str(n_err) ' errors in ' num2str(n_pts) ' points']);
    xlabel([num2str(n_err) ' errors in ' num2str(n_pts) ' points (0->1=' num2str(error1) ', 1->0=' num2str(error2) ')']);
end
% =======================================
%            PLOT COND PDFs
% =======================================
if strcmp(option, 'plot_cpdf') == 1,
    en_a = getappdata(0,'en_a');
    en_b = getappdata(0,'en_b');
    en_m = getappdata(0,'en_m');
    en_s = getappdata(0,'en_s');
    en_l = getappdata(0,'en_l');
    en_h = getappdata(0,'en_h');
    apriori_cur = getappdata(0,'apriori_cur');
    thresh_cur = getappdata(0,'thresh_cur');
    x_but = getappdata(0,'x_but');

    % -------------------------
    % Noise characteristics plot
    % -------------------------

    % -------------------------
    % Get parameter values
    % -------------------------
    low_val = str2double(get(en_l, 'string'));
    high_val = str2double(get(en_h, 'string'));

    figure(3)
    thr = str2double(get(thresh_cur, 'string'));
    
    subplot(212)  % plot conditional pdfs
    x=(low_val-2):.01:(high_val+2);
       p0 = str2double(get(apriori_cur, 'string'));
    if (get(x_but(3), 'Value')==1)       % Gaussian
       mu=str2double(get(en_m, 'String'));
       sigma=str2double(get(en_s, 'String'));
       plot(x, p0*gauss(x,low_val+mu,sigma), 'm', ...
            x, (1-p0)*gauss(x,high_val+mu, sigma), 'b');
        hold on
        ax_val = axis;
        plot([thr thr], [0 ax_val(4)], 'g' )
        hold off
        title('Weighted conditional distributions f_{Y|X=0}(y|X=0)*P(X=0) and f_{Y|X=1}(y|X=1)*P(X=1)')
        xlabel('y')
    elseif (get(x_but(2), 'Value')==1)   % Uniform
        aa=str2double(get(en_a, 'String'));
        bb=str2double(get(en_b, 'String'));
        plot([min(low_val-2, low_val+aa-2) low_val+aa low_val+aa low_val+bb low_val+bb max(high_val+2, high_val+bb+2)], ...
            [0 0 1/(bb-aa) 1/(bb-aa) 0 0], 'm', ...
            [min(low_val-2, high_val+aa-2) high_val+aa high_val+aa high_val+bb high_val+bb max(high_val+2, high_val+bb+2)], ...
            [0 0 1/(bb-aa) 1/(bb-aa) 0 0], 'b',  ...
            [thr thr], [0 (1/(bb-aa))*1.1], 'g');

        ax_val = axis;
        axis([ax_val(1:3) (1/(bb-aa))*1.1]);
        title('Weighted conditional distributions f_{Y|X=0}(y|X=0)*P(X=0) and f_{Y|X=1}(y|X=1)*P(X=1)')
        xlabel('y')
    else % no noise - show 'error' message
       clf
       plot([0 1], [0 1], 'k');
       axis('off');
       text(.3, .65, 'No plot applicable ... ');
       text(.3, .4,  'There is no noise.');
    end;
    if (get(x_but(1), 'Value')==0)       % Noise is added
        subplot(211)  % plot corrupted data values
        sig1 = getappdata(0,'sig1');
        sig2 = getappdata(0,'sig2');
        low_pts = find(sig1==min(sig1));
        high_pts = find(sig1==max(sig1));
        plot(sig2(low_pts),zeros(1,length(low_pts)),'mx',...
             sig2(high_pts),zeros(1,length(high_pts)),'bx', ...
             [thr thr], [-1 1], 'g');
        axis([ax_val(1:2) -1 1])
        title('Corrupted signal y(t_i) samples')
    end
end
% =======================================
%            RADIO BUTTONS 
% =======================================
if strcmp(option, 'radio1')==1,
    x_but = getappdata(0,'x_but');
    set(x_but(1), 'value', 1);
    set(x_but(2), 'value', 0);
    set(x_but(3), 'value', 0);
end
if strcmp(option, 'radio2')==1,
    x_but = getappdata(0,'x_but');
    set(x_but(1), 'value', 0);
    set(x_but(2), 'value', 1);
    set(x_but(3), 'value', 0);
end
if strcmp(option, 'radio3')==1,
    x_but = getappdata(0,'x_but');
    set(x_but(1), 'value', 0);
    set(x_but(2), 'value', 0);
    set(x_but(3), 'value', 1);
end
% =======================================
%            HELP
% =======================================
if strcmp(option, 'quit_demo') == 1,
    delete(get(0, 'children')); % should do same function as close all
    clear all
    close all
    return
end
if strcmp(option, 'help_gen') == 1,
    ttlStr='About the Signal Detection Demo...';
    hlpStr= ...                                           
        [' The demo shows samples of a binary signal       '  
         ' and allows the user to select the type of noise '
         ' and the amount of noise that is added to the    '
         ' signal during transmission. That corrupted      '
         ' signal needs to be thresholded to return it     '
         ' to a binary signal.                             '
         '                                                 '
         ' The demo will illustrate how the characteristics'
         ' of the signal and the noise affect the choice   '
         ' of thresholds and the amount of resulting error '
         ' after thresholding.                             '
         '                                                 '
         ' The user selects the noise distribution from    '
         ' the fx(x) radio buttons. The parameters to each '
         ' type of distribution are along side each option '
         ' and the desired number should be typed in the   '
         ' space.                                          '];

    helpdlg(hlpStr,ttlStr);
end
if strcmp(option, 'help_det') == 1,
    ttlStr='About the Signal Detection Demo...';
    hlpStr= ...                                           
        ['             Detection Theory                      '  
         '                                                   '  
         ' The goal is to set a threshold such that the      '  
         ' error on average will be the lowest. This         '  
         ' involves some knowledge of the statistics of      '  
         ' the signal and of the noise.                      '  
         '                                                   '  
         ' The expected error in the final signal from       '  
         '     the Total Probability Theorem is              '  
         '                                                   '  
         ' Prob(error)                                       '  
         ' = Prob(final signal has error|orig was high)*     '  
         '      Prob(orig signal being high) +               '  
         '   Prob(final signal has error|orig was low)*      '  
         '      Prob(orig signal being low)                  '  
         ' = Prob(final signal=low|orig was high)*           '  
         '      Prob(orig signal being high) +               '  
         '   Prob(final signal=high|orig was low)*           '  
         '      Prob(orig signal being low)                  '  
         '                                                   '];
    helpdlg(hlpStr,ttlStr);
end
if strcmp(option, 'help_apri') == 1,
    ttlStr='About the Signal Detection Demo...';
    hlpStr= ...                                           
        ['                                             '  
         '          Apriori Signal Characteristics     '  
         '                                             '  
         ' The Apriori signal probability parameter    '  
         ' sets the probability that the signal will   '  
         ' be low, and thus the probability that it    '  
         ' will be high. This parameter weighs in the  '
         ' choice of thresholds.                       '  
         '                                             '  
         ' see ''help Thresholds''                       ' ];
    helpdlg(hlpStr,ttlStr);
end
if strcmp(option, 'help_thr') == 1,
    ttlStr='About the Signal Detection Demo...';
    hlpStr= ...                                           
        ['                                                '  
         '             Thresholds                         '  
         '                                                '  
         ' Select a threshold to minimize the error as    ' 
         ' discussed in the help for ''Detection Theory.''  '  
         '                                                '  
         '    Prob(final signal=low|orig was high)*       '  
         '        Prob(orig signal being high)            '  
         ' in the Cond pdf plot is the area to the left   '  
         ' of threshold under the cyan plot               '  
         ' and                                            '  
         '    Prob(final signal=high|orig was low)*       '  
         '        Prob(orig signal being low)             '  
         ' in the Cond pdf plot is the area to the right  '  
         ' of threshold under the magenta plot.           '  
         '                                                '  
         ' To minimize this total area set the threshold  '
         ' where the two curves cross.                    '];
    helpdlg(hlpStr,ttlStr);
end
if strcmp(option, 'help_uni') == 1,
    ttlStr='About the Signal Detection Demo...';
    hlpStr= ...                                           
        ['                                             '  
         '          The Uniform Distribution           '  
         '                                             '  
         ' The function governing uniformly distributed'  
         ' random variables is:                        '
         '                                             '
         '                  0               x <  a     '
         ' fx(x)   =     1/(b-a)    a <= x <= b        '
         '                  0               x >  b     '
         '                                             '
         ' Where a and b are any real numbers with     '
         ' the requirement that  a < b .               '
         '                                             '
         ' a & b are the smallest and largest values   '
         ' that the uniform random variable may take   '
         ' on.                                         '
         '                                             ' ];

    helpdlg(hlpStr,ttlStr);
end
if strcmp(option, 'help_gau') == 1,
    ttlStr='About the Signal Detection Demo...';
    hlpStr= ...                                           
        ['                                              '  
         '            The Gaussian Distribution         '  
         '                                              '  
         ' The function governing Gaussian distributed  '  
         ' random variables is:                         '
         '                                              '
         '                                              '
         ' fx(x)  = (1/sqrt(2pi)*s)*exp(-0.5((x-m)/s)^2)'
         '                                              '
         '                                              '
         ' Where m(mu) and s(sigma) are any real numbers'
         '                                              '
         ' mu represents the mean of the random variable'
         ' and sigma represents the standard deviation  '  
         ' of the random variable.                      '  
         '                                              ' ];

    helpdlg(hlpStr,ttlStr);
end

% =======================================
%            WIDGET CALLBACKS
% =======================================

if strcmp(option, 'check_en_low') == 1,
    en_l = getappdata(0,'en_l');
    en_h = getappdata(0,'en_h');
    h_Plow = getappdata(0,'h_Plow');
    if str2double(get(en_l, 'String')) >= str2double(get(en_h, 'String')),  
        disp('ERROR: a Value must be smaller than high Value');
    else
        set(h_Plow, 'String',['Pr(x=' get(en_l,'string') ') = ']);
    end;

end;
if strcmp(option, 'check_en_high') == 1,
    en_l = getappdata(0,'en_l');
    en_h = getappdata(0,'en_h');
    if str2double(get(en_l, 'String')) >= str2double(get(en_h, 'String')),
        disp('ERROR: low Value must be smaller than high Value');
    end;
end;

if strcmp(option, 'check_en_a') == 1,
    en_a = getappdata(0,'en_a');
    en_b = getappdata(0,'en_b');
    if str2double(get(en_a, 'String')) >= str2double(get(en_b, 'String')),  
        disp('ERROR: a Value must be smaller than b Value');
    end;
end;
if strcmp(option, 'check_en_b') == 1,
    en_a = getappdata(0,'en_a');
    en_b = getappdata(0,'en_b');
    if str2double(get(en_a, 'String')) >= str2double(get(en_b, 'String')),
        disp('ERROR: a Value must be smaller than b Value');
    end;
end;
if strcmp(option, 'check_en_s') == 1,
    en_s = getappdata(0,'en_s');
    if str2double(get(en_s, 'String')) <= 0 ,
        disp('ERROR: sigma value must be positive');
    end;
end;

 
% make sure number is within range and is an integer
if strcmp(option, 'check_n_pts') == 1,
    en_n_pts = getappdata(0,'en_n_pts');
    n_pts = round(str2double(get(en_n_pts, 'string')));
    if n_pts > 100,  
	    set(en_n_pts, 'string', num2str(100) );
    end;
    if n_pts < 10,  
	    set(en_n_pts, 'string', num2str(10) );
    end;
    set(en_n_pts, 'string', num2str(n_pts) );
end;

end;% end of 'if nargin==1' 

if nargin == 0, % then first call to the program, so do main stuff
    % close all graphics windows so figures will wind up in the right window
    % close all;% should work, but not in ECSE version 4.0a
    delete(get(0, 'children'));% should do same function as close all
    clear all

% =======================================
%            CREATE WIDGETS
% =======================================
    %  put the control buttons, sliders and 
    %  text in the figure 1 of the module.

    % -----------------------------------
    % Create the figure and the tie to it
    % -----------------------------------
    fig1 = figure( 'units', 'normalized', ...
                   'Position', [30/1152, 150/900, 350/1152, 650/900], ...
                   'NumberTitle', 'off', ...
                   'Name', 'Signal Detection');
%                    'Color', [0.831373 0.815686 0.784314], ...
% 	Color = [0.831373 0.815686 0.784314]

    % ---------------
    % Title of frame
    % ---------------
    h0 = uicontrol(fig1, ...
                'Style', 'text', ...
                'String', 'Signal Detection', ...
                'FontWeight', 'bold', ...
                'FontSize',10, ...
                'units', 'normalized', ...
                'Position',[0 513/550 350/350 30/550]);
    BkCol=get(h0,'backgroundcolor');
    set(fig1,'color', BkCol);
    uicontrol(fig1, ...
                'Style', 'text', ...
                'String', 'in the Presence of Noise', ...
                'FontWeight', 'bold', ...
                'FontSize',10, ...
                'units', 'normalized', ...
                'Position',[0 495/550 350/350 25/550]);

    % -----------------------------------------------
    % Signal Characteristics
    % -----------------------------------------------
    uicontrol(fig1, ...
                'Style', 'text', ...
                'String', 'Signal Characteristics:', ...
                'FontWeight', 'bold', ...
                'units', 'normalized', ...
                'Position',[0 455/550 350/350 25/550]);
    % --- Low/High Values ---
    uicontrol(fig1, ...
                'Style', 'text', ...
                'String','Signal Values (x)', ...
                'HorizontalAlignment','left', ...
                'units', 'normalized', ...
                'Position',[50/350 430/550 110/350 30/550], ...
                'Value', 0);
    % editable text for low & high values
    uicontrol(fig1, ...
                'Style', 'text', ...
                'String','low=', ...
                'units', 'normalized', ...
                'Position',[160/350 430/550 40/350 30/550]);
    en_l = uicontrol(fig1, ...
                'Style', 'edit', ...
                'String', '0',  ...
                'CallBack', 'sig_det(''check_en_low'');', ...
                'units', 'normalized', ...
                'Position', [200/350 430/550 30/350 30/550] );

    uicontrol(fig1, ...
                'Style', 'text', ...
                'String','high=', ...
                'units', 'normalized', ...
                'Position',[230/350 430/550 40/350 30/550]);
    en_h = uicontrol(fig1, ...
                'Style', 'edit', ...
                'String', '1',  ...
                'CallBack', 'sig_det(''check_en_high'');', ...
                'units', 'normalized', ...
                'Position', [270/350 430/550 30/350 30/550] );
    setappdata(0,'en_l',en_l);
    setappdata(0,'en_h',en_h);

    % -----------------------------------------------
    % Input for prob that signal is 0 (min) value
    % -----------------------------------------------
    uicontrol(fig1, ...
                'Style', 'text', ...
                'String','Probability Signal is ''low'' ', ...
                'HorizontalAlignment','left', ...
                'units', 'normalized', ...
                'Position',[50/350 390/550 120/350 25/550]);
    h_Plow = uicontrol(fig1, ...
                'Style', 'text', ...
                'String',['Pr(x=' get(en_l,'string') ') = '], ...
                'HorizontalAlignment','left', ...
                'units', 'normalized', ...
                'Position',[200/350 390/550 70/350 25/550]);
    apriori_cur = uicontrol(fig1, ...
                'Style', 'edit', ...
                'String', '0.5', ...
                'units', 'normalized', ...
                'Position',[250/350 390/550 50/350 25/550]);
    setappdata(0,'h_Plow',h_Plow);
    setappdata(0,'apriori_cur',apriori_cur);
   
    % -----------------------------------------------
    % box for number of samples to show
    % -----------------------------------------------
    uicontrol(fig1, ...
                'Style', 'text', ...
                'String','Number of signal points: (N >= 10)', ...
                'HorizontalAlignment','left', ...
                'units', 'normalized', ...
                'Position',[50/350 340/550 200/350 30/550]);
    en_n_pts = uicontrol(fig1, ...
                'Style', 'edit', ...
                'String', '100',  ...
                'CallBack', 'sig_det(''check_n_pts'');', ...
                'units', 'normalized', ...
                'Position', [250/350 340/550 50/350 30/550] );
    setappdata(0,'en_n_pts', en_n_pts);

    % -----------------------------------------------
    % buttons for Fx(x) distribution type
    % -----------------------------------------------
    uicontrol(fig1, ...
                'Style', 'text', ...
                'String', 'Noise Characteristics:', ...
                'FontWeight', 'bold', ...
                'units', 'normalized', ...
                'Position',[0 270/550 350/350 25/550]);
    % delay updating character bitmap until button is pressed
    uicontrol(fig1, ...
                'Style', 'text', ...
                'String','Noise Distribution', ...
                'units', 'normalized', ...
                'Position',[50/350 245/550 250/350 25/550]);
    x_but(1) = uicontrol(fig1, ...
                'Style', 'radio', ...
                'String','No Noise', ...
                'units', 'normalized', ...
                'Position',[50/350 215/550 250/350 30/550], ...
                'CallBack', 'sig_det(''radio1'');', ...
                'Value', 1);
    % --- Uniform ---
    x_but(2) = uicontrol(fig1, ...
                'Style', 'radio', ...
                'String','Uniform [a,b]', ...
                'units', 'normalized', ...
                'Position',[50/350 185/550 140/350 30/550], ...
                'CallBack', 'sig_det(''radio2'');', ...
                'Value', 0);
    % editable text for a & b values
    uicontrol(fig1, ...
                'Style', 'text', ...
                'String','a=', ...
                'units', 'normalized', ...
                'Position',[190/350 180/550 25/350 30/550]);
    en_a = uicontrol(fig1, ...
                'Style', 'edit', ...
                'String', '0',  ...
                'CallBack', 'sig_det(''check_en_a'');', ...
                'units', 'normalized', ...
                'Position', [215/350 185/550 30/350 30/550] );

    uicontrol(fig1, ...
                'Style', 'text', ...
                'String','b=', ...
                'units', 'normalized', ...
                'Position',[245/350 180/550 25/350 30/550]);
    en_b = uicontrol(fig1, ...
                'Style', 'edit', ...
                'String', '1',  ...
                'CallBack', 'sig_det(''check_en_b'');', ...
                'units', 'normalized', ...
                'Position', [270/350 185/550 30/350 30/550] );
    setappdata(0,'en_a',en_a);
    setappdata(0,'en_b',en_b);

    % --- Gaussian ---
    x_but(3) = uicontrol(fig1, ...
                'Style', 'radio', ...
                'String','Gaussian[m,s]', ...
                'units', 'normalized', ...
                'Position',[50/350 155/550 140/350 30/550], ...
                'CallBack', 'sig_det(''radio3'');', ...
                'Value', 0);
    % editable text for m & s values
    uicontrol(fig1, ...
                'Style', 'text', ...
                'String','m=', ...
                'units', 'normalized', ...
                'Position',[190/350 150/550 25/350 30/550]);
    en_m = uicontrol(fig1, ...
                'Style', 'edit', ...
                'String', '0',  ...
                'units', 'normalized', ...
                'Position', [215/350 155/550 30/350 30/550]);

    uicontrol(fig1, ...
                'Style', 'text', ...
                'String','s=', ...
                'units', 'normalized', ...
                'Position',[245/350 150/550 25/350 30/550]);
    en_s = uicontrol(fig1, ...
                'Style', 'edit', ...
                'String', '0.5',  ...
                'CallBack', 'sig_det(''check_en_s'');', ...
                'units', 'normalized', ...
                'Position', [270/350 155/550 30/350 30/550] );

    setappdata(0,'en_m', en_m);
    setappdata(0,'en_s', en_s);
    setappdata(0,'x_but', x_but);

    % -----------------------------------------------
    % Input for threshold
    % -----------------------------------------------
    uicontrol(fig1, ...
                'Style', 'text', ...
                'String','Threshold', ...
                'units', 'normalized', ...
                'Position',[50/350 120/550 200/350 25/550]);
    thresh_cur = uicontrol(fig1, ...
                'Style', 'edit', ...
                'String', '0.5', ...
                'units', 'normalized', ...
                'Position',[250/350 120/550 50/350 25/550], ...
                'CallBack', 'sig_det(''check_thr_cur'');');
    setappdata(0,'thresh_cur',thresh_cur);

    % -----------------------------------------------
    % button for Plot conditional pdf's
    % -----------------------------------------------
    uicontrol(fig1, ...
                'Style', 'push', ...
                'String', 'Press Here to Show Conditional Data', ...
                'units', 'normalized', ...
                'Position',[50/350 15/550 250/350 20/550], ...
                'CallBack', 'sig_det(''plot_cpdf'');');

    % -----------------------------------------------
    % button for Refresh Data
    % -----------------------------------------------
    uicontrol(fig1, ...
                'Style', 'push', ...
                'String', 'Press Here to Generate Signal', ...
                'units', 'normalized', ...
                'Position',[50/350 50/550 250/350 20/550], ...
                'CallBack', 'sig_det(''create_signal'');');
   
    % -----------------------------------------------
    % Menu for Quit Demo
    % -----------------------------------------------
    % delay updating character bitmap until button is pressed
    uimenu(fig1, ...
                'Label', ' < Quit > ', ...
                'CallBack', 'sig_det(''quit_demo'')');

    % -----------------------------------------------
    % Menu for Help 
    % -----------------------------------------------
    % delay updating character bitmap until button is pressed
    help_menu = uimenu(fig1, ...
                'Label', '< GUI Help >  ');
    uimenu(help_menu, ...
                'Label','General', ...
                'CallBack', 'sig_det(''help_gen'')');
    uimenu(help_menu, ...
                'Label','Detection', ...
                'CallBack', 'sig_det(''help_det'')');
    uimenu(help_menu, ...
                'Label','Apriori Signal', ...
                'CallBack', 'sig_det(''help_apri'')');
    uimenu(help_menu, ...
                'Label','Thresholds', ...
                'CallBack', 'sig_det(''help_thr'')');
    uimenu(help_menu, ...
                'Label','Uniform Dist', ...
                'CallBack', 'sig_det(''help_uni'')');
    uimenu(help_menu, ...
                'Label','Gauss Dist', ...
                'CallBack', 'sig_det(''help_gau'')');

    figure(2)
    set(2, 'visible', 'on', ...
           'units', 'normalized', ...
           'Position', [.35   .45  .5   .45 ]);
    figure(3)
    set(3, 'visible', 'on', ...
           'units', 'normalized', ...
           'Position', [.35   .02  .5   .35 ]);

 sig_det('create_signal');
 sig_det('plot_cpdf');

end;% end of 'if nargin==0' 
end


% gauss.m
% returns gaussian function values
% Syntax: f = gauss(x,mu,sig)
%
function f = gauss(x,mu,sig)

    f = (1/(sqrt(2*pi)*sig))*exp(-0.5*((x-mu)/sig).^2);
end