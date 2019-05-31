using RollsMary.CreditControl.CreditControlService;
using RollsMary.CreditControl.Model;
using RollsMary.CreditControl.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.CreditControl.ViewModel {
    public class CCAgentIOUOsViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CCAgentIOUOsViewModel>(TypeKey);
        }

        private CreditControlRepository _repository = new CreditControlRepository();
        private string _sourceType = string.Empty;
        private List<GetCreditControlAgentIOUOutstandingResult> _exportData1 = new List<GetCreditControlAgentIOUOutstandingResult>();
        private List<GetCreditControlAgent_PenaltyResult> _exportData2 = new List<GetCreditControlAgent_PenaltyResult>();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CREDITCONTROL_IOUOS;
            ModuleTitle = Lang.txtCreditRecord;

            TitleName = Lang.txtCreditRecord;
            base.Set_ViewModel();
        }

        public override void Preload() {

            if (((AgentCreditControlModel)ParamIn).pPenaltyOnly == 'Y') {
                HeaderText = Lang.txtPenalty;
                Load_Penalty(((AgentCreditControlModel)ParamIn).bAgentCodeIn, ((AgentCreditControlModel)ParamIn).pIncludeSubsidiary);
            } else {
                if (((AgentCreditControlModel)ParamIn).pOverdueOnly == 'Y') {
                    HeaderText = Lang.global_txtExpired + Lang.txtCreditRecord;
                }
                Load_IOUOutstanding(((AgentCreditControlModel)ParamIn).bAgentCodeIn, ((AgentCreditControlModel)ParamIn).pIncludeSubsidiary, ((AgentCreditControlModel)ParamIn).pOverdueOnly, ((AgentCreditControlModel)ParamIn).pPenaltyOnly, ((AgentCreditControlModel)ParamIn).pBadDebtOnly);
            }

            base.Preload();
        }

        #region Data Binding

        private string __HeaderText = Lang.txtCreditRecord;

        public string HeaderText { get { return __HeaderText; } set { Set(() => HeaderText, ref __HeaderText, value); } }

        private ObservableCollection<object> _IOUOutstandingData;
        public ObservableCollection<object> IOUOutstandingData { get { return _IOUOutstandingData; } set { Set(() => IOUOutstandingData, ref _IOUOutstandingData, value); } }

        #endregion

        #region Function

        private async void Load_IOUOutstanding(string pAgentCodeIn, char pIncludeSubsidiary, char pOverdueOnly, char pPenaltyOnly, char pBadDebtOnly) {
            IsBusy = true;
            try {
                GetCreditControlAgentIOUOutstandingRp _u = await _repository.GetCreditControlAgentIOUOutstandingAsync(new GetCreditControlAgentIOUOutstandingRt() {
                    pAgentCodeIn = pAgentCodeIn,
                    pIncludeSubsidiary = pIncludeSubsidiary,
                    pOverdueOnly = pOverdueOnly,
                    pPenaltyOnly = pPenaltyOnly,
                    pBadDebtOnly = pBadDebtOnly,
                    bPageNum = 1,
                    bPageSize = -1
                });

                if (_u.wRecordCount > 0) {
                    IOUOutstandingData = new ObservableCollection<object>(_u.wLst);
                    _exportData1 = _u.wLst.ToList();
                    _sourceType = "GetCreditControlAgentIOUOutstandingResult";
                } else {
                    IOUOutstandingData = null;
                }
            } finally {
                IsBusy = false;
            }
        }

        private async void Load_Penalty(string pAgentCodeIn, char pIncludeSubsidiary) {
            IsBusy = true;
            try {
                GetCreditControlAgent_PenaltyRp _u = await _repository.GetCreditControlAgent_PenaltyAsync(new GetCreditControlAgent_PenaltyRt() { pAgentCodeIn = pAgentCodeIn, pIncludeSubsidiary = pIncludeSubsidiary, bPageNum = 1, bPageSize = -1 });

                if (_u.wRecordCount > 0) {
                    IOUOutstandingData = new ObservableCollection<object>(_u.wLst);
                    _exportData2 = _u.wLst.ToList();
                    _sourceType = "GetCreditControlAgent_PenaltyResult";
                } else {
                    IOUOutstandingData = null;
                }
            } finally {
                IsBusy = false;
            }
        }

        #endregion



        //public override void Run_ListViewExportCommand(object pListView) {
        //    if (_sourceType == "GetCreditControlAgentIOUOutstandingResult") {
        //        base.Base_ListViewExport<GetCreditControlAgentIOUOutstandingResult>(pListView, _exportData1);
        //    } else
        //        base.Base_ListViewExport<GetCreditControlAgent_PenaltyResult>(pListView, _exportData2);
        //}
    }

}