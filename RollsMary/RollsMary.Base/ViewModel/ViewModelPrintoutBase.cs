using GalaSoft.MvvmLight.CommandWpf;
using RollsMary.Base.BaseService;
using RollsMary.Base.Helpers;
using RollsMary.Base.Model.Messages;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Printing;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;

namespace RollsMary.Base.ViewModel {
    public class ViewModelPrintoutBase<T> : ViewModelBase where T : PrintMessageBase {

        private BaseRepository _repository = new BaseRepository();
        protected T _printObj;
        private ActionType _PageActionType;

        public T Msg {
            get { return _printObj; }
            set { Set(() => Msg, ref _printObj, value); }
        }

        public ViewModelPrintoutBase() {
            //GalaSoft.MvvmLight.Messaging.Messenger.Default.Register<T>(this, OnMessage);

        }

        public override void Preload() {
            if (ParamIn.bData is T) {
                OnMessage((T)ParamIn.bData);
            }
            base.Preload();
        }

        public override void Set_ViewModel() {
            this.FunctionCd = ViewModelCode.PRINTOUTBASE;
        }


        #region getter and setter

        private Dictionary<string, PrintoutAlignTypesRt> _eleStyle;
        public Dictionary<string, PrintoutAlignTypesRt> EleStyle {
            get { return _eleStyle; }
            set { Set(() => EleStyle, ref _eleStyle, value); }
        }

        #endregion

        #region ICommand
        private ICommand _printCommand;
        public ICommand PrintCommand {
            get {
                if (_printCommand == null) {
                    _printCommand = new RelayCommand<Visual>(OnPrintCommand);
                }
                return _printCommand;
            }
        }

        private ICommand _closeCommand;
        public ICommand CloseCommand {
            get {
                if (_closeCommand == null) {
                    _closeCommand = new RelayCommand(OnCloseCommand);
                }
                return _closeCommand;
            }
        }

        public ICommand _updatePosCommand;
        public ICommand UpdatePosCommand {
            get {
                if (_updatePosCommand == null) {
                    _updatePosCommand = new RelayCommand(OnUpdateCommand);
                }
                return _updatePosCommand;
            }
        }
        #endregion

        #region function
        private void OnPrintCommand(Visual visual) {
            _PageActionType = ActionType.PRINT;

            Canvas canvas = new Canvas();
            canvas.Height = Height;
            canvas.Width = Width;
            foreach (var item in Fields) {
                var t = new TextBlock();

                t.FontSize = item.FontSize;
                t.Text = item.Content;
                Canvas.SetLeft(t, item.Left);
                Canvas.SetTop(t, item.Top);
                canvas.Children.Add(t);
            }
            canvas.Measure(new Size(Width, Height));
            canvas.Arrange(new Rect(new Point(0, 0), canvas.DesiredSize));

            Check_ActionCodeProcess("PRINT", new ModelBase() { bData = canvas });
        }

        private void OnCloseCommand() {
            this.Run_CloseCommand();
        }


        private async void InitEleStyle() {
            if (_printObj != null) {
                var _rt = new GetPrintoutAlignLstRt() {
                    wCompGroupID = _printObj.wCompGroupID,
                    wTableName = _printObj.wTableName,
                    wLineGrp = _printObj.wLineGrp,
                    wRowID = _printObj.RowID,
                    wCompNo = _printObj.wCompNo,
                    wCageCodeIn = _printObj.wCageCodeIn,
                };
                var _rp = await _repository.GetPrintoutAlignLst(_rt);
                var _dic = new Dictionary<string, PrintoutAlignTypesRt>();
                if (_rp.m_lst != null && _rp.m_lst.Count() > 0) {
                    foreach (var item in _rp.m_lst) {
                        _dic.Add(item.key, item);
                    }
                    EleStyle = _dic;
                    ProcessData(EleStyle, _printObj.wSource);
                } else {
                    // 创建默认的元素坐标和style
                    InitEleStyleDefault();
                }
            }
        }

        #region Dynamic Printout for PrintLayoutView.xaml
        private ImageBrush _PrintBackground;
        public ImageBrush PrintBackground {
            get { return _PrintBackground; }
            set { Set(() => PrintBackground, ref _PrintBackground, value); }
        }
        private double _Width;
        public double Width {
            get { return _Width; }
            set { Set(() => Width, ref _Width, value); }
        }
        private double _Height;
        public double Height {
            get { return _Height; }
            set { Set(() => Height, ref _Height, value); }
        }
        private ObservableCollection<PrintoutAlignTypesRt> _Fields;
        public ObservableCollection<PrintoutAlignTypesRt> Fields {
            get { return _Fields; }
            set { Set(() => Fields, ref _Fields, value); }
        }
        private void ProcessData(Dictionary<string, PrintoutAlignTypesRt> __EleStyle, object source) {
            Fields = new ObservableCollection<PrintoutAlignTypesRt>();
            foreach (var item in __EleStyle.Values) {
                if (item.key == "wTxtGrpTotAmt_Cash" || item.key == "wTxtGrpTotAmt") {
                    item.Content = "";
                } else {
                    item.Content = (BindingEvaluator.GetValue(item.wFieldName, source, item.wConverter, item.wConverterParam, item.wStringFormat) ?? "").ToString();
                }

                //OP#34044 修改系統細項 澳門PRINTOUT 不出CNY
                if (item.key == "wCurrCName"
                    && (SysInfo.UcCompany.Where(q => q.wCompNo == _printObj.wCompNo).Select(s => s.wLocation).FirstOrDefault() == "macau")
                    && (BindingEvaluator.GetValue("wCurrCode", source).ToString() == "CNY")) {
                    item.Content = "";
                }
                
                Fields.Add(item);
            }

            if (IsShowPreviewCheckBox) {
                Fields.Add(new PrintoutAlignTypesRt() {
                    key = "IsPrintoutCheckBox",
                    Left = 650,
                    Top = 0
                });
            }
        }
        #endregion

        #region Dynamic checkbox for preview
        private bool _IsShowPreviewCheckBox = false;
        public bool IsShowPreviewCheckBox {
            get { return _IsShowPreviewCheckBox; }
            set { Set(() => _IsShowPreviewCheckBox, ref _IsShowPreviewCheckBox, value); }
        }

        private bool _IsPrintoutSelected = true;
        public bool IsPrintoutSelected {
            get { return _IsPrintoutSelected; }
            set { Set(() => IsPrintoutSelected, ref _IsPrintoutSelected, value); }
        }
        #endregion

        private void OnMessage(T msg) {
            Msg = msg;
            InitEleStyle();
            LoadData();
        }

        protected virtual async void LoadData() { }
        protected virtual void InitEleStyleDefault() { }

        private void OnUpdateCommand() {
            if (EleStyle != null && EleStyle.Values != null && EleStyle.Values.ToList().Where(r => r.Left < 0 || r.Top < 0 || r.Left > 800 || r.Top > 1200).Any()) {
                ShowMessage(DialogType.Warning, Lang.txtPosOutOfRange);
                return;
            }

            _PageActionType = ActionType.UPDATE;
            Check_ActionCodeProcess(_PageActionType.ToString(), new ModelBase() { });

        }

        public override async void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            //列印
            if (_PageActionType == ActionType.PRINT) {
                Visual visual = pParam.bData as Visual;
                try {
                    PrintDialog dialog = new PrintDialog();
                    var printers = new LocalPrintServer().GetPrintQueues();
                    var printer = printers.FirstOrDefault(p => p.Name == Msg.wPrinterName);//"PrimoPDF"
                    if (printer != null) {
                        dialog.PrintQueue = printer;
                        dialog.PrintVisual(visual, string.Empty);
                    } else if (dialog.ShowDialog() == true) {
                        dialog.PrintVisual(visual, string.Empty);
                    }

                    Run_CloseCommand(PopupResultType.Success);
                } catch (Exception ex) {
                    ShowMessage(DialogType.Error, ex.Message);
                }
            }
            //保存坐標
            else {
                var rt = new SetPrintoutAlignRt() {
                    m_lst = EleStyle.Values.ToArray(),
                    bMainCompNo = LoginInfo.wCompNo,
                };
                foreach (var e in rt.m_lst) {
                    e.wCompNo = LoginInfo.wCompNo;
                    e.wCageCodeIn = LoginInfo.wCageCodeIn;
                    e.wLineGrp = LoginInfo.wLineGrp ?? string.Empty;
                    e.wCompGroupID = LoginInfo.wCompGroupID ?? string.Empty;
                }
                var _rp = await _repository.SetPrintoutAlign(rt);
                if (_rp.msg != "OK") {
                    ShowMessage(DialogType.Error, _rp.msg);
                } else {
                    ShowMessage(DialogType.Information, RollsMary.Share.Resources.Lang.global_msgSuccess);
                }
            }
        }

        #endregion
    }
}
