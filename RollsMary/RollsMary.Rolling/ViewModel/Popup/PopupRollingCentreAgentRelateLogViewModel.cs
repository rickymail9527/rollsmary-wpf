using Newtonsoft.Json;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.Popup;
using RollsMary.Rolling.RollingService;
using RollsMary.Rolling.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Rolling.ViewModel.Popup {
    public class PopupRollingCentreAgentRelateLogViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupRollingCentreAgentRelateLogViewModel>(TypeKey);
        }

        private IRollingRepository __repository;
        private Base.Service.IBaseRepository __Baserepository;


        public PopupRollingCentreAgentRelateLogViewModel(IRollingRepository repository) {
            __repository = repository;
        }
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.AGENTRELATEDOUTSTANDING;

            ModuleTitle = Lang.typeAGENTRELATEDOUTSTANDING_Core;
            TitleName = Lang.typeAGENTRELATEDOUTSTANDING_Core;

            base.Set_ViewModel();
        }


        #region getter and setter


        private ObservableCollection<PopupRollingCentreAgentRelateLogModel> _OutstandingItemList;
        public ObservableCollection<PopupRollingCentreAgentRelateLogModel> OutstandingItemList {
            get { return _OutstandingItemList; }
            set { Set(() => OutstandingItemList, ref _OutstandingItemList, value); }
        }

        #endregion getter and setter



        #region public function
        public override void Preload() {

            LoadData(ParamIn.bGuid);
            base.Preload();

        }

        private async void LoadData(string pBatchGuid) {
            IsBusy = true;
            try {
                GetRollingCentreAgentRelateLogRp _u = await __repository.GetRollingCentreAgentRelateLogAsync(new GetRollingCentreAgentRelateLogRt() { pBatchGuid = pBatchGuid} );
                OutstandingItemList = new ObservableCollection<PopupRollingCentreAgentRelateLogModel>();
                if (_u.wRecordCount > 0) {
                    foreach (var item in _u.wLst) {

                        AgentRelatedOutstandingLogModel _LogData = JsonConvert.DeserializeObject<AgentRelatedOutstandingLogModel>(item.wLogData);

                        PopupRollingCentreAgentRelateLogModel _OutstandingItem = new PopupRollingCentreAgentRelateLogModel() {
                            wUptBy = item.wUpdBy,
                            wAuthBy = item.wAuthBy,
                            wUptByCName = item.wUpdByCName,
                            wAuthByCName = item.wAuthByCName,
                            wUpdByUsrId = item.wUpdByUsrId,
                            wAuthByUsrId = item.wAuthByUsrId,
                            wCurDateTime = item.wCurDateTime,
                            RelatedAgentVM = new PopupAgentRelatedOutstandingViewModel(__Baserepository) {}
                        };

                        _OutstandingItem.RelatedAgentVM.LoadFromLogData(_LogData.GetAgentRelatedOutstandingData);
                        _OutstandingItem.RelatedAgentVM.LoadFromLogData_SetRelatedAgentData(_LogData.GetSMSAgentOutstandingData, _LogData.GetSMSAgentCreditLabelData);
                        _OutstandingItem.RelatedAgentVM.LoadFromLogData_SetRelatedCustPitData(_LogData.GetRecentPitTranData);

                        OutstandingItemList.Add(_OutstandingItem);
                    }    
                } 
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }


        #endregion

        
    }

    public class PopupRollingCentreAgentRelateLogModel {
        public DateTime wCurDateTime { get; set; }
        public long wUptBy { get; set; }
        public long wAuthBy { get; set; }
        public string wUptByCName { get; set; }
        public string wAuthByCName { get; set; }
        public string wUpdByUsrId { get; set; }
        public string wAuthByUsrId { get; set; }

        public string wUserString {
            get {
                string _rtn = string.Concat(Lang.global_txtUpdBy, ": " , wUptByCName , '(' , wUpdByUsrId, ')', "\r\n");
                _rtn = string.Concat(_rtn , Lang.wAuthCName, ": ", wAuthByCName, '(', wAuthByUsrId, ')');
                return _rtn;
            }
        }

        public PopupAgentRelatedOutstandingViewModel RelatedAgentVM { get; set; }
    }
}
