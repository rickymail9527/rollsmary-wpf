using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Marketing.ViewModel {
    public class MDAgentFollowPreviewViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<MDAgentFollowPreviewViewModel>(TypeKey);
        }

        private IMarketingRepository _repository;

        public MDAgentFollowPreviewViewModel(IMarketingRepository pRepository) {
            _repository = pRepository;

        }

        #region "getters and setters"
        private long _AgentFollowMovementRid;
        public long AgentFollowMovementRid {
            get { return _AgentFollowMovementRid; }
            set { Set(() => AgentFollowMovementRid, ref _AgentFollowMovementRid, value); }
        }

        private List<GetMDAgentFollowMovementDtlResult> _MDAgentFollowMovementDtlList;
        public List<GetMDAgentFollowMovementDtlResult> MDAgentFollowMovementDtlList {
            get {
                return _MDAgentFollowMovementDtlList;
            }
            set {
                Set(() => MDAgentFollowMovementDtlList, ref _MDAgentFollowMovementDtlList, value);
            }
        }

        private GetMDAgentFollowMovement_ByRowIDResult _MDAgentFollowMovementData;
        public GetMDAgentFollowMovement_ByRowIDResult MDAgentFollowMovementData {
            get {
                return _MDAgentFollowMovementData;
            }
            set {
                Set(() => MDAgentFollowMovementData, ref _MDAgentFollowMovementData, value);
            }
        }

        private String _wUpdateByCName;
        public String wUpdateByCName {
            get { return _wUpdateByCName; }
            set { Set(() => wUpdateByCName, ref _wUpdateByCName, value); }
        }

        private DateTime _wUpdateDt;
        public DateTime wUpdateDt {
            get { return _wUpdateDt; }
            set { Set(() => wUpdateDt, ref _wUpdateDt, value); }
        }

        #endregion "getters and setters"

        #region "public function"
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.MDAGENTFOLLOWPREVIEW;
            TitleName = Lang.typeMDAGENTFOLLOWPREVIEW_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            if (ParamIn != null) {
                AgentFollowMovementRid = ParamIn.bRowID;
            }
            LoadMDAgentFollowMovementData();
            LoadData();

            base.Preload();
        }

        public override void Run_PrintCommand() {
            string strExtend = string.Format("pReport={0}&pAgentFollowMovementRid={1}&pUpdBy={2}&pLineGrp={3}", "AtRptMDAgentFollowReport", AgentFollowMovementRid, LoginInfo.wUserRid, LoginInfo.wLineGrp);
            Call_ActiveReport(strExtend, base.FunctionCd, Lang.txtRptMDAgentFollowMovementDtl);
            base.Run_PrintCommand();
        }


        #endregion "public function"

        #region "private function"

        private async void Call_ActiveReport(string pParam, string pFunctionCd = null, string pReportName = "", int filterRowNumber = 0) {
            GetActiveRptRp _grp = new GetActiveRptRp();
            string _taskKey = Variable.Get_IncrementTaskKey("Report");
            bool _isNoData = false;
            IsBusy = true;

            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    SetTaskInProgress(true, "Pdf", _taskKey, pReportName, true, null, "", "", null);
                    _grp = await _repository.GetActiveReport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0) {
                            _isNoData = true;
                            throw new CustomException(Lang.global_msgNoRecord);
                        }
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.PDF, 0);
                    } else {
                        _isNoData = true;
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg + _grp.msgInfo);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
                bool _isShowMsg = (_isNoData) ? false : true;
                bool _isRemoveProgress = (_isNoData) ? true : false;
                SetTaskInProgress(false, "Pdf", _taskKey, pReportName, true, new ModelBase() { bData = _grp.pData, bFunctionCd = pFunctionCd, bActionType = ActionType.PRINT }, "RollsMary.Report.dll", "RollsMary.Report.View.ReportOperationView", null, _isRemoveProgress, _isShowMsg);
            }
        }

        private async void LoadData() {
            try {
                IsBusy = true;
                GetMDAgentFollowMovementDtlRt _rt = new GetMDAgentFollowMovementDtlRt() { pAgentFollowTranRid = AgentFollowMovementRid, pUsrRid = LoginInfo.wUserRid ?? 0, pLineGrp = LoginInfo.wLineGrp, pIsOnlyAgentFollowMovementDtl = "Y" };
                GetMDAgentFollowMovementDtlRp _rp = await _repository.GetMDAgentFollowMovementDtlAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        MDAgentFollowMovementDtlList = new List<GetMDAgentFollowMovementDtlResult>(_rp.wLst);
                    } else {
                        if (MDAgentFollowMovementDtlList != null) {
                            MDAgentFollowMovementDtlList.Clear();
                        }
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }


            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadMDAgentFollowMovementData() {
            try {
                GetMDAgentFollowMovement_ByRowIDRt _rt = new GetMDAgentFollowMovement_ByRowIDRt() { pAgentFollowMovementRid = AgentFollowMovementRid, pUsrRid = LoginInfo.wUserRid ?? 0, pLineGrp = LoginInfo.wLineGrp };
                GetMDAgentFollowMovement_ByRowIDRp _rp = await _repository.GetMDAgentFollowMovement_ByRowIDAsync(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        MDAgentFollowMovementData = _rp.wLst.FirstOrDefault();
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                }


            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
            }

        }

        #endregion "private function"


    }


}
