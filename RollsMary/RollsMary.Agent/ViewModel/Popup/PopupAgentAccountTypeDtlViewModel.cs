using GalaSoft.MvvmLight.Command;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Windows.Forms;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel.Popup {
    public class PopupAgentAccountTypeDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            if (_UcAgentCodeVM != null) {
                _UcAgentCodeVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupAgentAccountTypeDtlViewModel>(TypeKey);
        }

        private IAgentRepository __repository;
        /// <summary>
        /// 第一次Save時， 要強制彈出經手人
        /// </summary>
        private bool __isFirstSave = true;

        public PopupAgentAccountTypeDtlViewModel(IAgentRepository pRepository) {
            __repository = pRepository;
        }

        private bool IswAccountTypeUpLevel = true;

        private RollsMary.Base.ViewModel.UserControls.UcAgentViewModel _UcAgentCodeVM;
        public RollsMary.Base.ViewModel.UserControls.UcAgentViewModel UcAgentCodeVM {
            get {
                //Load when using control
                if (_UcAgentCodeVM == null) {
                    _UcAgentCodeVM = new RollsMary.Base.ViewModel.UserControls.UcAgentViewModel(this.FunctionCd);
                }
                return _UcAgentCodeVM;
            }
        }

        private GetAgent_ByKeyResult _agentDtlResult;
        public GetAgent_ByKeyResult AgentDtlResult {
            get {
                return _agentDtlResult;
            }
            set {
                Set(() => AgentDtlResult, ref _agentDtlResult, value);
            }
        }

        private string __wAccountType_Org;
        public string wAccountType_Org {
            get { return __wAccountType_Org; }
            set {
                Set(() => wAccountType_Org, ref __wAccountType_Org, value);
            }
        }

        private string __wAccountType_New;
        public string wAccountType_New {
            get {
                return __wAccountType_New;
            }
            set {
                Set(() => wAccountType_New, ref __wAccountType_New, value);
                GetAccountTypeUpDownLevel();
                RaisePropertyChanged("VisExtendDate");
                RaisePropertyChanged("VisAgentAccountTypeInfo_Org");
            }
        }

        private string __LevelDate_Org;
        public string LevelDate_Org {
            get { return __LevelDate_Org; }
            set {
                Set(() => LevelDate_Org, ref __LevelDate_Org, value);
            }
        }

        private string __MemberDate_Org;
        public string MemberDate_Org {
            get { return __MemberDate_Org; }
            set {
                Set(() => MemberDate_Org, ref __MemberDate_Org, value);
            }
        }

        private string __SpecApprovalType;
        public string SpecApprovalType {
            get { return __SpecApprovalType; }
            set {
                Set(() => SpecApprovalType, ref __SpecApprovalType, value);
            }
        }

        private GetAgentUpLvlAccountTypeByAgentCodeInResult __AgentInfo_UpLvl;
        public GetAgentUpLvlAccountTypeByAgentCodeInResult AgentInfo_UpLvl {
            get { return __AgentInfo_UpLvl; }
            set {
                Set(() => AgentInfo_UpLvl, ref __AgentInfo_UpLvl, value);
            }
        }

        private GetAgentAccTypeInfoByAgentCodeInV4Result __AgentAccTypeInfo;
        public GetAgentAccTypeInfoByAgentCodeInV4Result AgentAccTypeInfo {
            get { return __AgentAccTypeInfo; }
            set {
                Set(() => AgentAccTypeInfo, ref __AgentAccTypeInfo, value);
            }
        }

        private string __EditRemark;
        public string EditRemark {
            get { return __EditRemark; }
            set {
                Set(() => EditRemark, ref __EditRemark, value);
            }
        }

        private string __AgentAccountTypeInfo_Org;
        public string AgentAccountTypeInfo_Org {
            get { return __AgentAccountTypeInfo_Org; }
            set {
                Set(() => AgentAccountTypeInfo_Org, ref __AgentAccountTypeInfo_Org, value);
            }
        }

        private string __AgentAccountTypeDateInfo_Org;
        public string AgentAccountTypeDateInfo_Org {
            get { return __AgentAccountTypeDateInfo_Org; }
            set {
                Set(() => AgentAccountTypeDateInfo_Org, ref __AgentAccountTypeDateInfo_Org, value);
            }
        }

        private string __LevelDateExtendType = "";
        public string LevelDateExtendType {
            get { return __LevelDateExtendType; }
            set {
                Set(() => LevelDateExtendType, ref __LevelDateExtendType, value);
                RaisePropertyChanged("VisLevelDateNewYearMth");
            }
        }

        private string __MemberDateExtendType = "";
        public string MemberDateExtendType {
            get { return __MemberDateExtendType; }
            set {
                Set(() => MemberDateExtendType, ref __MemberDateExtendType, value);
                RaisePropertyChanged("VisMemberDateNewYearMth");
            }
        }

        public bool VisAgentAccountTypeInfo_Org {
            get {
                return wAccountType_Org != wAccountType_New;
            }
        }


        public bool VisExtendDate {
            get {
                return IswAccountTypeUpLevel;
            }
        }

        public bool VisLevelDateNewYearMth {
            get {
                return IswAccountTypeUpLevel && LevelDateExtendType == "SELECT_MONTH";
            }
        }

        public bool VisMemberDateNewYearMth {
            get {
                return IswAccountTypeUpLevel && MemberDateExtendType == "SELECT_MONTH";
            }
        }

        private bool __IsEnabledLevelDateNewYearMth = true;
        public bool IsEnabledLevelDateNewYearMth {
            get { return __IsEnabledLevelDateNewYearMth; }
            set {
                Set(() => IsEnabledLevelDateNewYearMth, ref __IsEnabledLevelDateNewYearMth, value);
            }
        }

        private bool __IsEnabledMemberDateNewYearMth = true;
        public bool IsEnabledMemberDateNewYearMth {
            get { return __IsEnabledMemberDateNewYearMth; }
            set {
                Set(() => IsEnabledMemberDateNewYearMth, ref __IsEnabledMemberDateNewYearMth, value);
            }
        }


        public List<Option> LevelDateExtendTypeLst {
            get {
                return Share.Global.OptionLst.AccTypeDateExtendTypeLst.Options.ToList();
            }
        }
        public List<Option> MemberDateExtendTypeLst {
            get {
                return Share.Global.OptionLst.AccTypeDateExtendTypeLst.Options.ToList();
            }
        }
        public List<Option> AgentAccountTypeLst {
            get {
                return Share.Global.OptionLst.AgentAccountTypeLst.Options_AccountTypeAll.ToList();
            }
        }

        private GetLookUpItemListByTypesResult[] _SpecApprovalTypeLst;
        public GetLookUpItemListByTypesResult[] SpecApprovalTypeLst {
            get { return _SpecApprovalTypeLst; }
            set {
                Set(() => SpecApprovalTypeLst, ref _SpecApprovalTypeLst, value);
            }
        }

        public List<Option> YearLstResult {
            get {
                return RollsMary.Share.Global.OptionLst.YearLst.ExtendOptions;
            }
        }

        public List<Option> MonthLstResult {
            get {
                return RollsMary.Share.Global.OptionLst.MonthLst.Options;
            }
        }

        private string _LevelYear = DateTime.UtcNow.AddHours(8).Year.ToString();
        public string LevelYear {
            get {
                return _LevelYear;
            }
            set {
                Set(() => LevelYear, ref _LevelYear, value);
                if (AgentDtlResult != null && VisLevelDateNewYearMth) {
                    GetLevelDateNewYearMth();
                }
            }

        }


        private string _LevelMonth = DateTime.UtcNow.AddHours(8).Month.ToString().PadLeft(2, '0');
        public string LevelMonth {
            get {
                return _LevelMonth;
            }
            set {
                Set(() => LevelMonth, ref _LevelMonth, value);
                if (AgentDtlResult != null && VisLevelDateNewYearMth) {
                    GetLevelDateNewYearMth();
                }
            }

        }

        private string _MemberYear = DateTime.UtcNow.AddHours(8).Year.ToString();
        public string MemberYear {
            get {
                return _MemberYear;
            }
            set {
                Set(() => MemberYear, ref _MemberYear, value);
                if (AgentDtlResult != null && VisMemberDateNewYearMth) {
                    GetMemberDateNewYearMth();
                }
            }

        }

        private string _MemberMonth = DateTime.UtcNow.AddHours(8).Month.ToString().PadLeft(2, '0');
        public string MemberMonth {
            get {
                return _MemberMonth;
            }
            set {
                Set(() => MemberMonth, ref _MemberMonth, value);
                if (AgentDtlResult != null && VisMemberDateNewYearMth) {
                    GetMemberDateNewYearMth();
                }
            }

        }
        public string LevelYearMth {
            get { return string.Format("{0}{1}", LevelYear, LevelMonth); }
            set {
                LevelYear = value.Substring(0, 4);
                LevelMonth = value.Substring(4, 2);
            }
        }

        public string MemberYearMth {
            get { return string.Format("{0}{1}", MemberYear, MemberMonth); }
            set {
                MemberYear = value.Substring(0, 4);
                MemberMonth = value.Substring(4, 2);
            }
        }

        private bool __IsPopDate = false;
        public bool IsPopDate {
            get { return __IsPopDate; }
            set {
                Set(() => IsPopDate, ref __IsPopDate, value);
            }
        }

        private ICommand _ImportCommand;

        public ICommand ImportCommand {
            get {
                if (_ImportCommand == null) {
                    _ImportCommand = new RelayCommand(OnImportCommand);
                }
                return _ImportCommand;
            }
        }

        private ICommand _ExportSampleCommand;

        public ICommand ExportSampleCommand {
            get {
                if (_ExportSampleCommand == null) {
                    _ExportSampleCommand = new RelayCommand(OnExcelReport);
                }
                return _ExportSampleCommand;
            }
        }

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPAGENTACCOUNTTYPEDTL;
            //SetDtlTitleName(Lang.txtAgentExtMembership);
            TitleName = Lang.txtUpdateAgentAccountType;
            ModuleTitle = Lang.txtUpdateAgentAccountType;
            __isFirstSave = true;

            base.Set_ViewModel();
        }

        public override void Preload() {
            if (!string.IsNullOrWhiteSpace(ParamIn.bAgentCodeIn)) {
                LoadAgent();
            }

            base.Preload();
        }

        public override void Run_SaveCommand() {
            //2019-05-30  save 的時候, 需要行動碼. 有時會顯示出要求行動碼, 但是會有時閃走左.,
            //2019-5-29 Poup時Click有填經手人, 再Save時就不會再操作,所以加上,不管外面有沒填過, 都再填一次
            //if (RollsMary.Share.Global.LoginInfo.RoleFunctionList.Where(s => s.wFunctionCd == this.FunctionCd && s.wActionType == "VIEW" && s.wChkStaffCard == 'Y').Count() > 0) {
            if (__isFirstSave) {
                __isFirstSave = false;
                Check_ActionCodeProcess(ActionType.UPDATE.ToString(), null, FunctionCd, null, false);
            } else {
                SaveData();
            }
        
            //} else {
            //    //外面沒填經手人, 本身會彈經手人, 避免彈兩次
            //    SaveData();
            //}

            base.Run_SaveCommand();
        }
        //2019-05-28 加上經手人check
        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pFunctionCd == "POPUPAGENTACCTYPEIMPORTPREVIEW") {
                __isFirstSave = false;
                OpenFileDialog openFileDialog1 = new OpenFileDialog();
                openFileDialog1.Filter = "Excel Files|*.xls;*.xlsx;";
                DialogResult result = openFileDialog1.ShowDialog();
                if (result == DialogResult.OK) {
                    CreatePopup(typeof(View.Popup.PopUpAgentAccTypeImportPreviewView), "", new ModelBase() {
                        bFunctionCd = ViewModelCode.POPUPAGENTACCTYPEIMPORTPREVIEW,
                        bData = openFileDialog1.FileName,
                    }, true, ActionType.EDIT);
                }
            } else if (pActionType == ActionType.UPDATE.ToString()) {
                SaveData();
            }

        }

        private async void LoadAgent() {
            try {
                IsBusy = true;
                GetLookUpItemListByTypes();
                GetAgent_ByKeyRp _rp = await __repository.GetAgent_ByKey(null, ParamIn.bAgentCodeIn);
                if (_rp != null && _rp.msg == "OK" && _rp.wResult != null) {
                    AgentDtlResult = _rp.wResult;
                    UcAgentCodeVM.wAgentCodeIn = AgentDtlResult.wAgentCodeIn;
                    __wAccountType_Org = _rp.wResult.wAccountType;
                    wAccountType_New = _rp.wResult.wAccountType;
                    //2020-05-19 取戶口級別時間(舊)&會籍時間(舊)
                    GetAgentAccTypeInfoByAgentCodeInV4Rp _v4rp = await __repository.GetAgentAccTypeInfoByAgentCodeInV4(new GetAgentAccTypeInfoByAgentCodeInV4Rt {
                        pAgentCodeIn = AgentDtlResult.wAgentCodeIn
                    });
                    if (_v4rp.msg == "OK" && _v4rp.wRecordCount > 0) {
                        string _wLevelDateStr = string.Empty;
                        string _wMemberDateStr = string.Empty;
                        AgentAccTypeInfo = _v4rp.wLst.FirstOrDefault();
                        DateTime? _LevelDate = AgentAccTypeInfo.LevelDate;
                        if (_LevelDate != null) {
                            _wLevelDateStr = ((DateTime)_LevelDate).ToString(ConstantString.STR_DATE);
                            if (_wLevelDateStr == ConstantString.STR_VALID_DATE_PERMANENT) {
                                _wLevelDateStr = Lang.txtLevelDateOrg + ":" + Lang.DatePermanent;
                            } else {
                                _wLevelDateStr = Lang.txtLevelDateOrg + ":" + _wLevelDateStr;
                                LevelYearMth = ((DateTime)_LevelDate).ToString(ConstantString.STR_DATE_YEARMTH);
                            }
                        }
                        DateTime? _MemberDate = AgentAccTypeInfo.MemberDate;
                        if (_MemberDate != null) {
                            _wMemberDateStr = ((DateTime)_MemberDate).ToString(ConstantString.STR_DATE);
                            if (_wMemberDateStr == ConstantString.STR_VALID_DATE_PERMANENT) {
                                _wMemberDateStr = Lang.txtMemberDateOrg + ":" + Lang.DatePermanent;
                            } else {
                                _wMemberDateStr = Lang.txtMemberDateOrg + ":" + _wMemberDateStr;
                                MemberYearMth = ((DateTime)_MemberDate).ToString(ConstantString.STR_DATE_YEARMTH);
                            }
                        }
                        AgentAccountTypeDateInfo_Org = _wLevelDateStr + " " + _wMemberDateStr;

                        LevelDate_Org = LevelYearMth;
                        MemberDate_Org = MemberYearMth;
                    }
                    //2019-20-25  取上線信息，用於保存判斷
                    var _rp2 = await __repository.GetAgentUpLvlAccountTypeByAgentCodeIn(new GetByAgentCodeIn { pAgentCodeIn = UcAgentCodeVM.wAgentCodeIn });
                    if (_rp2 != null && _rp2.msg == "OK") {
                        AgentInfo_UpLvl = _rp2.wLst.FirstOrDefault();
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\r\n" + _rp.msg);
                    }

                    if (AgentDtlResult.wStatus == 'I' || AgentDtlResult.wStatus == 'T') {
                        ShowMessage(DialogType.Error, Lang.msgCannotSaveInactiveAndTerminate);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\r\n" + _rp.msg);
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\r\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }


        private void GetAccountTypeUpDownLevel() {
            string sOld = string.IsNullOrWhiteSpace(wAccountType_Org) ? "" : wAccountType_Org.Substring(0, 1);
            string sNew = string.IsNullOrWhiteSpace(wAccountType_New) ? "" : wAccountType_New.Substring(0, 1);

            if (wAccountType_Org != wAccountType_New) {
                string wAccountTypeOrg = Share.Global.OptionLst.AgentAccountTypeLst.Options_All.Where(x => x.Key.Equals(wAccountType_Org)).Select(x => x.Title).FirstOrDefault();
                AgentAccountTypeInfo_Org = Lang.txtAccountTypeOrg + ":" + wAccountTypeOrg;
            }

            //2020-05-18 OP#35292,判斷會籍升降級
            if (sOld == sNew) {
                if (int.Parse(wAccountType_Org.Substring(2, 1)) <= int.Parse(wAccountType_New.Substring(2, 1))) {
                    IswAccountTypeUpLevel = true;
                } else {
                    IswAccountTypeUpLevel = false;
                }
            } else if (sOld != sNew) {
                if (sOld == "S" && sNew == "N") {
                    ShowMessage(DialogType.Error, Lang.msgEditAgentTypeErr6);
                } else if (sOld == "N" && (sNew == "A" || sNew == "G" || sNew == "S")) {
                    IswAccountTypeUpLevel = true;
                } else if ((sOld == "G" || sOld == "A") && sNew == "N") {
                    IswAccountTypeUpLevel = false;
                }
            }

            //2020-05-18 OP#35292,如果這個戶口, 是 A01, S01, N01, G01 便不能選擇級別日期, 因為他們沒有任何級別日期可以延,如果是N01,S01,S02會籍日期不可延長
            string[] showLevelDatewAccountType = { "N01", "G01", "A01", "S01" };
            string[] showMemberDatewAccountType = { "N01", "S01", "S02" };
            if (showLevelDatewAccountType.Contains(wAccountType_New) || !VisExtendDate) {
                LevelDateExtendType = "";
                IsEnabledLevelDateNewYearMth = false;
            } else {
                IsEnabledLevelDateNewYearMth = true;
            }
            if (showMemberDatewAccountType.Contains(wAccountType_New) || !VisExtendDate) {
                MemberDateExtendType = "";
                IsEnabledMemberDateNewYearMth = false;
            } else {
                IsEnabledMemberDateNewYearMth = true;
            }

            GetLookUpItemListByTypes();
        }

        private void GetLookUpItemListByTypes() {
            var lookUpItemRt = new GetLookUpItemListByTypesRt();
            lookUpItemRt.pRecTypes = string.Format("|{0}|{1}|", LookupType.ACCTYPE_SPEC_APPROVAL_TYPE, LookupType.ACCTYPE_SPEC_APPROVAL_DN_TYPE);
            var lookUpItemRp = __repository.GetLookUpItemListByTypes(lookUpItemRt);
            if (lookUpItemRp.wResult != null) {
                if (IswAccountTypeUpLevel) {
                    SpecApprovalTypeLst = lookUpItemRp.wResult[LookupType.ACCTYPE_SPEC_APPROVAL_TYPE];
                } else {
                    SpecApprovalTypeLst = lookUpItemRp.wResult[LookupType.ACCTYPE_SPEC_APPROVAL_DN_TYPE];
                }
            }
        }
        private void GetLevelDateNewYearMth() {
            string wCurYearMth = DateTime.UtcNow.AddHours(8).ToString("yyyyMM");
            if (string.Compare(LevelYear + LevelMonth, wCurYearMth) < 0) {
                ShowMessage(DialogType.Error, Lang.msgEditAgentTypeErr7);
            } else {
                //如果只修改了級別日期,  會先顯示他們系統幫他們延伸的日期
                int ExtendMonth = (int.Parse(LevelYearMth.Substring(0, 4)) - int.Parse(LevelDate_Org.Substring(0, 4))) * 12 + int.Parse(LevelYearMth.Substring(4, 2)) - int.Parse(LevelDate_Org.Substring(4, 2));
                MemberYearMth = DateTime.ParseExact(MemberDate_Org + "01", "yyyyMMdd", System.Globalization.CultureInfo.CurrentCulture).AddMonths(ExtendMonth).ToString("yyyyMM");
            }

        }

        private void GetMemberDateNewYearMth() {
            string wCurYearMth = DateTime.UtcNow.AddHours(8).ToString("yyyyMM");
            if (string.Compare(MemberYearMth, wCurYearMth) < 0) {
                ShowMessage(DialogType.Error, Lang.msgEditAgentTypeErr7);
            }

        }

        public override bool Before_SaveCommand() {
            AgentDtlResult.wAccountType = wAccountType_New;

            if (AgentDtlResult == null) {
                return false;
            }

            if (AgentDtlResult.wStatus == 'I' || AgentDtlResult.wStatus == 'T') {
                ShowMessage(DialogType.Error, Lang.msgCannotSaveInactiveAndTerminate);
                return false;
            }

            if (string.IsNullOrWhiteSpace(SpecApprovalType)) {
                ShowMessage(DialogType.Error, Lang.statusPlsSelect + Lang.txtSpecApprovalType);
                return false;
            }

            if (string.IsNullOrWhiteSpace(LevelDateExtendType) && IsEnabledLevelDateNewYearMth) {
                ShowMessage(DialogType.Error, Lang.statusPlsSelect + Lang.txtLevelDateExtend);
                return false;
            }

            if (string.IsNullOrWhiteSpace(MemberDateExtendType) && IsEnabledMemberDateNewYearMth) {
                ShowMessage(DialogType.Error, Lang.statusPlsSelect + Lang.txtMemberDateExtend);
                return false;
            }

            if (string.IsNullOrWhiteSpace(EditRemark)) {
                ShowMessage(DialogType.Error, Lang.msgInfoPlsInput + Lang.global_txtRemark);
                return false;
            }

            if (string.IsNullOrWhiteSpace(AgentDtlResult.wAccountType)) {
                ShowMessage(DialogType.Error, Lang.statusPlsSelect + Lang.wAccountType);
                return false;
            }

            //2019-10-16 OP#33693 [新會籍] 手動編輯會籍功能優化 1.再沒有任何升降級的限制，任何level都可以隨時更改會籍 2.身份限制還是存在，上線是代理，下線必是尊盈，上線是玩家，下線必定是尊悅，如果上線是股東，下線只能是尊盈3.可save同層級
            string sNew = AgentDtlResult.wAccountType.Substring(0, 1);
            if (AgentInfo_UpLvl.wIsShareAgent == "Y") {
                if (sNew != "S") {
                    ShowMessage(DialogType.Error, Lang.msgEditAgentTypeErr1);

                    return false;
                }
            } else if (AgentInfo_UpLvl.wIsShareAgentLvl == "Y" || AgentInfo_UpLvl.wAgentTypeLvl == "AGENT") {
                if (sNew != "N" && sNew != "A") {
                    if (AgentInfo_UpLvl.wAgentLevel <= 3) {
                        ShowMessage(DialogType.Error, Lang.msgEditAgentTypeErr2);
                    } else {
                        ShowMessage(DialogType.Error, Lang.msgEditAgentTypeErr3);
                    }
                    return false;
                }
            } else {
                if (sNew != "N" && sNew != "G") {
                    if (AgentInfo_UpLvl.wAgentLevel <= 3) {
                        ShowMessage(DialogType.Error, Lang.msgEditAgentTypeErr4);
                    } else {
                        ShowMessage(DialogType.Error, Lang.msgEditAgentTypeErr5);
                    }
                    return false;
                }
            }


            //2019-10-16 OP#33693 去掉下列判斷條件

            //if (AgentDtlResult.wAccountType == wAccountType_Org) {
            //    ShowMessage(DialogType.Error, Lang.msgEditAgentTypeNoChange);
            //    return false;
            //}

            //string sNew = AgentDtlResult.wAccountType.Substring(0, 1);
            //string sOld = string.IsNullOrWhiteSpace(wAccountType_Org) ? "" : wAccountType_Org.Substring(0, 1);
            //string sUpLvl = string.IsNullOrWhiteSpace(wAccountType_UpLvl) ? "" : wAccountType_UpLvl.Substring(0, 1);

            //2019-09-10 10:18:05 OP#33491, LEVEL3的尊悅戶口可以更改到任何級別（尊悅標準，尊悅星級，尊悅王者），尊華會可以改到尊悅層級 
            //級別說明:N 尊華,G 尊悅, A 尊盈,S 尊皇
            //if (AgentDtlResult.wAgentLevel < 3) {
            //    if (sOld == "A" && sNew == "N") {
            //        ShowMessage(DialogType.Error, Lang.msgEditAgentTypeLevel3ErrA);
            //        return false;
            //    } else if (!(sOld == "G" && sNew == "N")) {
            //        ShowMessage(DialogType.Error, Lang.msgEditAgentTypeLevel3Err);
            //        return false;
            //    }
            //} else if (AgentDtlResult.wAgentLevel == 3) {
            //    if (sOld == "A" && sNew == "N") {
            //        ShowMessage(DialogType.Error, Lang.msgEditAgentTypeLevel3ErrA);
            //        return false;
            //    } else if (!((sOld == "G" && sNew == "N") || (sOld == "G" && sNew == "G") || (sOld == "N" && sNew == "G"))) {
            //        ShowMessage(DialogType.Error, Lang.msgEditAgentTypeLevel3Err);
            //        return false;
            //    }
            //} else {
            //    if (!(sNew == "N"
            //        || (sOld == "A" && sNew == "A")
            //        || (sOld == "G" && sNew == "G")
            //        || (sOld == "N" && sNew == "A" && (sUpLvl == "A" || sUpLvl == "S"))
            //        || (sOld == "N" && AgentDtlResult.wAccountType == "G01" && sUpLvl == "G"))) {
            //        ShowMessage(DialogType.Error, Lang.msgEditAgentTypeErr);
            //        return false;
            //    }
            //}

            return base.Before_SaveCommand();
        }

        private async void SaveData(bool _TryRun = true) {
            IsBusy = true;
            try {
                ParamBaseJsonDataModel _pBaseJsonData = new ParamBaseJsonDataModel() {
                    TestModel = _TryRun ? 1 : 0,
                    UpdDataSource = "PopupAgentAccountTypeDtlViewModel",
                    UpdDataAction = "MANUAL_CHG_ACCT_TYPE",
                    SysRemark = "#AgentAccountTypeDtlViewModel#",
                    UpdBy = (base.UpdateUserRid ?? 0),
                    ReturnResultSet = "Y"
                };
                ParamJsonDataModel _paramJsonData = new ParamJsonDataModel() {
                    AgentCodeIn = AgentDtlResult.wAgentCodeIn,
                    AccountType_Org = wAccountType_Org,
                    AccountType_New = wAccountType_New,
                    LevelDate_Org = AgentAccTypeInfo.LevelDate,
                    MemberDate_Org = AgentAccTypeInfo.MemberDate,
                    LevelDate_Extend_Type = LevelDateExtendType,
                    LevelDate_New_YearMth = (LevelDateExtendType != "SELECT_MONTH") ? "" : LevelYearMth,//UcDateVM1.wYearMth,
                    MemberDate_Extend_Type = MemberDateExtendType,
                    MemberDate_New_YearMth = (MemberDateExtendType != "SELECT_MONTH") ? "" : MemberYearMth,//UcDateVM2.wYearMth,
                    SpecApprovalType = SpecApprovalType,
                    Remark = EditRemark
                };
                var _rtn = await __repository.SetProcessManualAgentAccountTypeV4(new SetProcessManualAgentAccountTypeV4Rt {
                    pBaseJsonData = _pBaseJsonData,
                    pJsonData = _paramJsonData
                });
                if (_rtn.msg == "OK") {
                    //2020-05-19 手動編輯頁面點保存時,加一個Preview
                    if (_TryRun) {
                        PopupPage(_rtn);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        //refresh查數易AccountType
                        Messenger.Default.Send<MessengerAction>(MessengerAction.RETURN_REFRESH);
                        Run_CloseCommand(true);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void PopupPage(SetProcessManualAgentAccountTypeV4Rp pData) {
            if (pData != null) {
                SetProcessManualAgentAccountTypeV4Result _result = pData.wLst.FirstOrDefault();
                if (_result.ChkIsValid == "Y") {
                    bool _rtnResult = CreatePopup(typeof(RollsMary.Agent.View.Popup.PopupAgentAccountTypeConfirmPreviewView), "POPUPAGENTACCOUNTTYPECONFIRMPREVIEW", new ModelBase() { bData = _result, bType = IswAccountTypeUpLevel ? "Y" : "N" });
                    if (_rtnResult) {
                        SaveData(false);
                    }
                } else {
                    ShowMessage(DialogType.Error, _result.ChkErrMsg);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + pData.msg);
            }
        }

        private void OnImportCommand() {
            Check_ActionCodeProcess(ActionType.UPDATE.ToString(), null, "POPUPAGENTACCTYPEIMPORTPREVIEW", null, false);



            //    try {
            //        IsBusy = true;
            //        string strConn = "Provider=Microsoft.ACE.OLEDB.12.0;Data Source=" + file + "; Extended Properties=\"Excel 12.0;HDR=YES;IMEX=0\"";
            //        OleDbConnection conn = new OleDbConnection(strConn);
            //        conn.Open();
            //        string sheet1 = conn.GetSchema("Tables").Rows[0]["TABLE_NAME"].ToString();
            //        OleDbCommand oconn = new OleDbCommand("select * from [" + sheet1 + "]", conn);

            //        OleDbDataReader myReader = oconn.ExecuteReader(CommandBehavior.CloseConnection);

            //        conn.Close();

            //        if (IsVaild) {
            //            // Import(ImportLst);
            //        }

            //    } catch (Exception ex) {
            //        ShowMessage(DialogType.Error, ex.Message);
            //    } finally {
            //        IsBusy = false;
            //    }

        }
        //private async void Import(List<BlackListImportDataModel> pList) {
        //    List<GetBlackListImportResult> _dtlRst = new List<GetBlackListImportResult>();
        //    try {
        //        SetBaseRp _rp = await _repository.SetBlackListImport(pList);
        //        if (_rp.msg == "OK") {
        //            LoadData();
        //        } else {
        //            ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
        //        }
        //    } catch (Exception _ex) {

        //        ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _ex.Message);
        //    }


        //}
        private void OnExcelReport() {
            string strExtend = string.Empty;

            strExtend = string.Format("pReport={0}", "EXAGENTACCOUNTTYPEIMPORTDTL_Template");

            Call_ExcelExport(strExtend, base.FunctionCd);
        }
        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            IsBusy = true;
            try {
                GenAccessTokenRp _rp = await __repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await __repository.GetExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg);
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
            }
        }

    }
}
