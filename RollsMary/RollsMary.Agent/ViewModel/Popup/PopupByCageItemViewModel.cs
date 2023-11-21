using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Agent.Service.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Agent.ViewModel.Popup {
    public class PopupByCageItemViewModel : ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupByCageItemViewModel>(TypeKey);
        }

        #region properties

        private IAgentRepository __repository;
        private string __listViewName = string.Empty;

        #endregion

        #region constructor

        public PopupByCageItemViewModel() {
            __repository = new AgentRepository();
        }

        #endregion constructor

        #region getter and setter
        public bool IsShowHiddenPlay {
            get {
                return RollingTranDtl.Count(x => x.wIsHiddenPlay == "Y") > 0;
            }
        }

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

        private ObservableCollection<GetRollingByYearMthResult> _rollingTranDtl;

        public ObservableCollection<GetRollingByYearMthResult> RollingTranDtl { get { return _rollingTranDtl; } set { Set(() => RollingTranDtl, ref _rollingTranDtl, value); } }

        private ObservableCollection<GetAgentTypeRatioResult> _agentTypeRatioLst;

        public ObservableCollection<GetAgentTypeRatioResult> AgentTypeRatioLst { get { return _agentTypeRatioLst; } set { Set(() => AgentTypeRatioLst, ref _agentTypeRatioLst, value); } }

        private ObservableCollection<GetAgentCredit_AgentCodeInResult> _AgentCreditLst;
        public ObservableCollection<GetAgentCredit_AgentCodeInResult> AgentCreditLst { get { return _AgentCreditLst; } set { Set(() => AgentCreditLst, ref _AgentCreditLst, value); } }

        private ObservableCollection<GetAgentSummary_CustomerByAgentCodeResult> _AgentSummaryCustomerLst;
        public ObservableCollection<GetAgentSummary_CustomerByAgentCodeResult> AgentSummaryCustomerLst { get { return _AgentSummaryCustomerLst; } set { Set(() => AgentSummaryCustomerLst, ref _AgentSummaryCustomerLst, value); } }

        private ObservableCollection<GetExpTranByAgentCageResult> _ExpTranByAgentCageLst;
        public ObservableCollection<GetExpTranByAgentCageResult> ExpTranByAgentCageLst { get { return _ExpTranByAgentCageLst; } set { Set(() => ExpTranByAgentCageLst, ref _ExpTranByAgentCageLst, value); } }

        private Int32 _wRecordCount = 0;
        public Int32 wRecordCount { get { return _wRecordCount; } set { Set(() => wRecordCount, ref _wRecordCount, value); } }

        //private string _visCreditRemark = "Y";
        //public string VisCreditRemark { get { return _visCreditRemark; } set { Set(() => _visCreditRemark, ref _visCreditRemark, value); } }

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
                    if (ParamIn.bData is GetRollingByYearMthRp) {
                        GetRollingByYearMthRp _rollTranDtlRp = ParamIn.bData as GetRollingByYearMthRp;
                        RollingTranDtl = new ObservableCollection<GetRollingByYearMthResult>(_rollTranDtlRp.wLst);
                        wRecordCount = RollingTranDtl.Count;
                        VisRollingDtl = Visibility.Visible;
                        __listViewName = "RollingDtl";
                    }
                } else if (ParamIn.bMsg == "AgentCredit") {
                    LoadAgentCredit();
                } else if (ParamIn.bMsg == "CustomerRatio") {
                    LoadCustomerRatio();
                } else if (ParamIn.bMsg == "AgentTypeRatio") {
                    GetAgentTypeRatioRp _agentTypeRatioRp = ParamIn.bData as GetAgentTypeRatioRp;
                    AgentTypeRatioLst = new ObservableCollection<GetAgentTypeRatioResult>(_agentTypeRatioRp.wLst);
                    wRecordCount = AgentTypeRatioLst.Count;
                    VisAgentTypeRatio = Visibility.Visible;
                    __listViewName = "AgentTypeRatio";
                } else if (ParamIn.bMsg == "ExpBF") {
                    Set_CommandEnable(CommandLst.ExportCommand, true);
                    LoadExpBF();
                }
            }
            base.Preload();
        }

        public override void Run_ListViewExportCommand(object pListView) {
            if (__listViewName == "RollingDtl")
                base.Base_ListViewExport<GetRollingByYearMthResult>(pListView, RollingTranDtl);
            else if (__listViewName == "CustomerRatio")//這里是否需要匯出？
                base.Base_ListViewExport<GetRollingByYearMthResult>(pListView, AgentSummaryCustomerLst);
            else if (__listViewName == "ExpBF")
                base.Base_ListViewExport<GetExpTranByAgentCageResult>(pListView, ExpTranByAgentCageLst);
            else
                base.Base_ListViewExport<GetAgentCredit_AgentCodeInResult>(pListView);
        }

        public override void Run_ExportCommand() {
            if (ParamIn.bMsg == "ExpBF") {
                ExpTranModel _expRecord = ParamIn as ExpTranModel;
                string strExtend = string.Format("pReport={0}&pAgentCodeIn={1}&pCageCodeIn={2}&pCardCodeIn={3}&pExpGroup={4}&pYearMth={5}&pCardExpType={6}&pLineGrp={7}",
                                    "rCardExpense", _expRecord.bAgentCodeIn, "", _expRecord.pCardCodeIn, "UO", _expRecord.pYearMth, _expRecord.pCardExpType, LoginInfo.wLineGrp);
                Call_ExcelExport(strExtend, "rCardExpense");
            }
        }

        #endregion public functions

        #region private functions

        private async void LoadAgentCredit() {
            IsBusy = true;
            try {
                __listViewName = "AgentCredit";
                VisAgentCredit = Visibility.Visible;
                GetAgentByCodeInRt _rt = new GetAgentByCodeInRt() { pAgentCodeIn = ParamIn.bAgentCodeIn, bUserLineGrp = LoginInfo.wLineGrp };
                GetAgentCredit_AgentCodeInRp _u = await __repository.GetAgentCredit_AgentCodeIn(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        AgentCreditLst = new ObservableCollection<GetAgentCredit_AgentCodeInResult>(_u.wLst);
                        wRecordCount = AgentCreditLst.Count;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }

        }

        private async void LoadCustomerRatio() {
            IsBusy = true;
            try {
                __listViewName = "CustomerRatio";
                VisCustRatioDtl = Visibility.Visible;
                GetAgentSummary_CustomerByAgentCodeRt _rt = new GetAgentSummary_CustomerByAgentCodeRt() {
                    pLineGrp = LoginInfo.wLineGrp,
                    pAgentCode = "",
                    pAgentCodeIn = ParamIn.bAgentCodeIn,
                    pCompNo = LoginInfo.wCompNo,
                    pCageCodeIn = LoginInfo.wCageCodeIn,
                    pIncludeTerminate = "",
                    pLocation = LoginInfo.wLocation,
                    bUserLineGrp = LoginInfo.wLineGrp,
                    pYearMth = ParamIn.bRefNo,//為了少加一個字段，這裡先用bRefNo存放YearMth
                    pType = "D"
                };
                GetAgentSummary_CustomerByAgentCodeRp _u = await __repository.GetAgentSummary_CustomerByAgentCode(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        AgentSummaryCustomerLst = new ObservableCollection<GetAgentSummary_CustomerByAgentCodeResult>(_u.wLst);
                        wRecordCount = AgentSummaryCustomerLst.Count;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }

        }

        private async void LoadExpBF() {
            IsBusy = true;
            try {
                __listViewName = "ExpBF";
                VisExpBF = Visibility.Visible;
                GetExpTranByAgentCageRt _rt = new GetExpTranByAgentCageRt() {
                    pAgentCodeIn = ((ExpTranModel)ParamIn).bAgentCodeIn,
                    pCageCodeIn = "",
                    pCardCodeIn = ((ExpTranModel)ParamIn).pCardCodeIn,
                    pExpGroup = "UO",
                    pExpType = ((ExpTranModel)ParamIn).pCardExpType,
                    pYearMth = ((ExpTranModel)ParamIn).pYearMth,
                    pLineGrp = LoginInfo.wLineGrp,
                    pExcludePrePayCard = "",
                    pLocationGrp = ""
                };
                GetExpTranByAgentCageRp _u = await __repository.GetExpTranByAgentCageTask(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        ExpTranByAgentCageLst = new ObservableCollection<GetExpTranByAgentCageResult>(_u.wLst.OrderByDescending(p => p.wCurDateTime));
                        wRecordCount = ExpTranByAgentCageLst.Count;
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void SetColumn() {
            //if (LoginInfo.wSHRDeptHiddenModeOn == "Y") {
            //    VisCreditRemark = "N";
            //}

            HideColumns = LoginInfo.wSHRDeptHiddenModeOn == "Y" ? "11" : "";
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            try {
                GenAccessTokenRp _rp = await __repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await __repository.GetExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new Share.Helper.CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (Share.Helper.CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            }

            #endregion private functions
        }
    }
}
