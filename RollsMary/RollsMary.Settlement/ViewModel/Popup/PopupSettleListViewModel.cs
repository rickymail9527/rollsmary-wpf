using RollsMary.Base.ViewModel;
using RollsMary.Settlement.Service;
using RollsMary.Settlement.SettlementService;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Windows;

namespace RollsMary.Settlement.ViewModel.Popup {
    public class PopupSettleListViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupSettleListViewModel>(TypeKey);
        }

        #region properties

        private ISettlementRepository __repository;
        private string __listViewName = string.Empty;

        #endregion

        #region constructor

        public PopupSettleListViewModel() {
            __repository = new SettlementRepository();
        }

        #endregion constructor

        #region getter and setter

        private Visibility _visRollingDtl = Visibility.Collapsed;
        public Visibility VisRollingDtl { get { return _visRollingDtl; } set { Set(() => VisRollingDtl, ref _visRollingDtl, value); } }

        private Visibility _visAgentCredit = Visibility.Collapsed;
        public Visibility VisAgentCredit { get { return _visAgentCredit; } set { Set(() => VisAgentCredit, ref _visAgentCredit, value); } }

        private Visibility _visCustRatioDtl = Visibility.Collapsed;
        public Visibility VisCustRatioDtl { get { return _visCustRatioDtl; } set { Set(() => VisCustRatioDtl, ref _visCustRatioDtl, value); } }

        private Visibility _visAgentTypeRatio = Visibility.Collapsed;
        public Visibility VisAgentTypeRatio { get { return _visAgentTypeRatio; } set { Set(() => VisAgentTypeRatio, ref _visAgentTypeRatio, value); } }

        private Visibility _visExpBF = Visibility.Collapsed;
        public Visibility VisExpBF { get { return _visExpBF; } set { Set(() => VisExpBF, ref _visExpBF, value); } }

        private ObservableCollection<GetSettleInstantRollingDtlResult> _rollingTranDtl;
        public ObservableCollection<GetSettleInstantRollingDtlResult> RollingTranDtl { get { return _rollingTranDtl; } set { Set(() => RollingTranDtl, ref _rollingTranDtl, value); } }

        private Int32 _wRecordCount = 0;
        public Int32 wRecordCount { get { return _wRecordCount; } set { Set(() => wRecordCount, ref _wRecordCount, value); } }


        private string __HideColumns = "30";

        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }
        #endregion getter and setter

        #region public functions

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.EXPENDCARDINOROUTSIDE;
            ModuleTitle = Lang.typeEXPENDCARDINOROUTSIDE_Core;
            this.TitleName = Lang.typeEXPENDCARDINOROUTSIDE_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            Set_CommandEnable(CommandLst.ExportCommand, false);
            if (ParamIn != null) {
                if (ParamIn.bMsg == "RollingDtl") {
                    if (ParamIn.bData is GetSettleInstantRollingDtlRp) {
                        GetSettleInstantRollingDtlRp _rollTranDtlRp = ParamIn.bData as GetSettleInstantRollingDtlRp;
                        RollingTranDtl = new ObservableCollection<GetSettleInstantRollingDtlResult>(_rollTranDtlRp.wLst);
                        wRecordCount = RollingTranDtl.Count;
                        VisRollingDtl = Visibility.Visible;
                        __listViewName = "RollingDtl";
                    }
                }
            }
            base.Preload();
        }


        #endregion public functions



    }
}
