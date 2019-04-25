using GalaSoft.MvvmLight.Command;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Operate.ViewModel.Popup {
    /// <summary>
    ///   路址
    /// </summary>
    public class PopupRouteLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupRouteLstViewModel>(TypeKey);
        }

        #region private properties
        private double __maxWebWidth = 1136;
        private double __maxWebHeight = 600;
        private OperateDbRepository __repositoryDb;
        #endregion

        #region Constructor
        public PopupRouteLstViewModel() {
            __repositoryDb = new OperateDbRepository();
        }
        #endregion

        #region  override
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPROUTELST;
            ModuleTitle = Lang.typePOPUPROUTELST_Core;
            TitleName = Lang.typePOPUPROUTELST_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {
            LoadData();
            base.Preload();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (VisWbRouteHist == Visibility.Visible) {
                VisWbRouteHist = Visibility.Collapsed;
                VisRouteList = Visibility.Visible;
            } else {
                PopupClose(true);
            }
        }
        #endregion

        #region getters and setters
        private double _CurWidth = Application.Current.MainWindow.ActualWidth;
        public double CurWidth {
            get { return _CurWidth; }
            set { Set(() => CurWidth, ref _CurWidth, value); }
        }

        private double _CurHeight = Application.Current.MainWindow.ActualHeight;
        public double CurHeight {
            get { return _CurHeight; }
            set { Set(() => CurHeight, ref _CurHeight, value); }
        }

        private double _WebWidth;
        public double WebWidth {
            get { return _WebWidth; }
            set { Set(() => WebWidth, ref _WebWidth, value); }
        }

        private double _WebHeight;
        public double WebHeight {
            get { return _WebHeight; }
            set { Set(() => WebHeight, ref _WebHeight, value); }
        }

        private Visibility _VisRouteList = Visibility.Visible;
        public Visibility VisRouteList {
            get { return _VisRouteList; }
            set { Set(() => VisRouteList, ref _VisRouteList, value); }
        }

        private Visibility _VisWbRouteHist = Visibility.Collapsed;
        public Visibility VisWbRouteHist {
            get { return _VisWbRouteHist; }
            set { Set(() => VisWbRouteHist, ref _VisWbRouteHist, value); }
        }

        private ObservableCollection<OP_RouteHist> _RouteLstResult;
        public ObservableCollection<OP_RouteHist> RouteLstResult {
            get { return _RouteLstResult; }
            set { Set(() => RouteLstResult, ref _RouteLstResult, value); }
        }

        private Uri _WbRouteHistResult;
        public Uri WbRouteHistResult {
            get { return _WbRouteHistResult; }
            set { Set(() => WbRouteHistResult, ref _WbRouteHistResult, value); }
        }
        #endregion

        #region Command
        private ICommand _ShowCommand;
        public ICommand ShowCommand {
            get {
                if (_ShowCommand == null) {
                    _ShowCommand = new RelayCommand<OP_RouteHist>((param) => OnShow(param));
                }
                return _ShowCommand;
            }
        }

        private ICommand _ConfirmCommand;
        public ICommand ConfirmCommand {
            get {
                if (_ConfirmCommand == null) {
                    _ConfirmCommand = new RelayCommand(OnConfirm);
                }
                return _ConfirmCommand;
            }

        }
        #endregion

        #region private function
        private async void LoadData() {
            IsBusy = true;
            try {
                if (ParamIn != null && ParamIn.bRt is GetRouteListRt) {
                    GetRouteListRt _rt = ParamIn.bRt as GetRouteListRt;
                    if (string.IsNullOrEmpty(_rt.pUserID) && string.IsNullOrEmpty(_rt.pPassword)) {
                        ShowMessage(DialogType.Information, Lang.global_msgInfoMissingGunter);
                    } else {
                        GetRouteListRp _rp = await __repositoryDb.GetRouteList(_rt);
                        if (_rp.msg == "OK") {
                            if (_rp.wRecordCount > 0) {
                                RouteLstResult = new ObservableCollection<OP_RouteHist>(_rp.wLst);
                            } else {
                                if (RouteLstResult != null) {
                                    RouteLstResult.Clear();
                                }
                                ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                            }
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                        }
                    }
                }
            } finally {
                IsBusy = false;
            }
        }

        private void OnShow(OP_RouteHist pRecord) {
            if (pRecord != null) {
                string _requestStr = pRecord.wRouteURL + "?wUserID=" + pRecord.wGunterLogin + "&wGameDay=" + pRecord.wGameDay;
                WbRouteHistResult = new Uri(_requestStr);

                double _width = CurWidth * 0.75;
                double _height = CurHeight * 0.75;

                if (_width >= __maxWebWidth && _height >= __maxWebHeight) {
                    _width = __maxWebWidth;
                    _height = __maxWebHeight;
                } else {
                    if ((_width / __maxWebWidth) > (_height / __maxWebHeight)) {
                        _height = __maxWebHeight * (_height / __maxWebHeight);
                        _width = __maxWebWidth * (_height / __maxWebHeight);
                    } else {
                        _height = __maxWebHeight * (_width / __maxWebWidth);
                        _width = __maxWebWidth * (_width / __maxWebWidth);
                    }
                }

                WebWidth = _width;
                WebHeight = _height;

                VisRouteList = Visibility.Collapsed;
                VisWbRouteHist = Visibility.Visible;
            }
        }

        private void OnConfirm() {
            Check_ActionCodeProcess("CONFIRM", new ModelBase() { });
        }
        #endregion
    }
}