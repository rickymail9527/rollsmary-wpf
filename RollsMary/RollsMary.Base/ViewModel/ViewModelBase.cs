using CefSharp;
using GalaSoft.MvvmLight.Messaging;
using RollsMary.Base.BaseService;
using RollsMary.Base.Model;
using RollsMary.Base.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text.RegularExpressions;
using System.Threading;
using System.Threading.Tasks;

namespace RollsMary.Base.ViewModel {

    public partial class ViewModelBase : GalaSoft.MvvmLight.ViewModelBase, IDisposable {

        #region private properties

        private BaseRepository _repository = new BaseRepository();
        private ModelBase __checkActionCodeParam;
        private List<NavigationItemModel> __navigationItemList = new List<NavigationItemModel>();
        private string __titleName = "";
        private ActionType __PageActionType;
        private string __baseTitleName = "";
        private bool __isDtlTitle = false;
        protected bool __isBusy;
        protected bool __isBusy2;
        protected bool __isDirty = false;
        protected bool __isSave = false;
        protected bool __isError = false;

        private string __wToken;
        private long? __AgentLock_RowID = null;
        public string __PageAgentCodeIn = ""; // For AgentLock | IVR | eUserEnquiryLog AgentCodeIn, Please pass it before save
        public string __EnquiryAgentCodeIn = ""; // For eUserEnquiryLog AgentCodeIn, Please pass it when check action code
        public string __PageIVRLang = ""; //OP#19745 IVR 行動語音認證 提交之後 的IVR Lang要跟回行動語音認證, Please pass it before save
        public string __PageUpLvlAgentCodeIn = "";
        public string __PageAgentType = "";
        public bool __PageIsV2 = false;
        private List<GetAgentLock_ByRowIDResult> __AgentLockData;

        public bool BaseIsTelB { get { return SysInfo.IsTelB; } }

        public bool __storeOut_Limit_Check = false; //Checking for Store Out Limit - false popup auth | true Pass

        private string[] _NicknameViolateLst = { "小姐", "少姐", "先生" };

        /// <summary>
        /// Event in DB for check popup IVR and Auth
        /// </summary>
        private DataTable dtFunctionEvent = null;

        #endregion private properties

        //Constructor
        public ViewModelBase() {
            CefSharpSettings.ShutdownOnExit = false;
            Set_ViewModel();
        }

        #region getters and setters

        public List<NavigationItemModel> NavigationItemList {
            get { return __navigationItemList; }
            set { Set(() => NavigationItemList, ref __navigationItemList, value); }
        }

        public ActionType PageActionType {
            get { return __PageActionType; }
            set {
                Set(() => PageActionType, ref __PageActionType, value);
                if (__isDtlTitle) {
                    UpdateDtlTitleName();
                }
            }
        }

        public bool IsByPassIVR { get; private set; }

        public long? UpdateUserRid { get; private set; }

        public string UpdateUserActionCd { get; private set; } //經手人明文

        public long? ByPassIVRUpdateUserRid { get; set; }

        public long? AssignUpdateUserRid { get; set; }

        public long? UpdateAuthRid { get; private set; }

        public string TitleName { get { return __titleName; } set { Set(() => TitleName, ref __titleName, value); } }

        public void SetDtlTitleName(string baseTitleName) {
            __baseTitleName = baseTitleName;
            __isDtlTitle = true;
            UpdateDtlTitleName();
        }

        private void UpdateDtlTitleName() {
            if (PageActionType.HasFlag(ActionType.INSERT)) {
                TitleName = string.Format("{0}{1}", Lang.global_btnAdd, __baseTitleName);
            } else {
                TitleName = string.Format("{0}{1}", Lang.global_btnEdit, __baseTitleName);
            }
        }

        public bool IsBusy {
            get {
                return __isBusy;
            }
            set {
                Set(() => IsBusy, ref __isBusy, value);
                Variable.TypeKeyIsBusyDict[this.TypeKey] = value;
                TypeKey = TypeKey;
                Variable.OnGlobalPropertyChanged(Variable.Type.TypeKeyIsBusy.ToString());
            }
        }

        public bool IsBusy2 {
            get {
                return __isBusy2;
            }
            set {
                Set(() => IsBusy2, ref __isBusy2, value);
                Variable.TypeKeyIsBusyDict[this.TypeKey] = value;
                TypeKey = TypeKey;
                Variable.OnGlobalPropertyChanged(Variable.Type.TypeKeyIsBusy.ToString());
            }
        }

        private bool __isInitState = true;
        public bool IsInitState {
            get { return __isInitState; }
            set { Set(() => IsInitState, ref __isInitState, value); }
        }

        public bool IsDirty {
            get {
                return __isDirty;
            }
            set {
                __isDirty = value;
                IsSave = !value;
            }
        }

        public bool IsSave {
            get {
                return __isSave;
            }
            set {
                __isSave = value;
            }
        }

        public bool IsError {
            get {
                return __isError;
            }
            set {
                __isError = value;
            }
        }

        public async void SetTaskInProgress(bool pIsInProgress, string pTypeKey = "DEFAULT", string pTaskKey = "", string pTaskName = "", bool pPopupWhenTrigger = false, ModelBase pParam = null, string pNewLibraryName = "", string pNewNamespace = "", string pViewInstanceKey = "DEFAULT", bool pRemoveAfterFinished = false, bool pIsShowProgressFinishedMessage = true) {

            TypeKeyTaskModel __typeKeyTask = new TypeKeyTaskModel() {
                TypeKey = pTypeKey.ToUpper() == "DEFAULT" ? TypeKey : pTypeKey,
                TaskKey = pTaskKey,
                TaskName = string.IsNullOrEmpty(pTaskName) ? TitleName : pTaskName,
                IsInProgress = pIsInProgress,
                IsTargetPopup = pPopupWhenTrigger,
                RemoveAfterFinished = pRemoveAfterFinished,
                OriPageLibraryName = LibraryName,
                OriPageNamespace = ClassNamespace,
                TargetPageLibraryName = (pViewInstanceKey == "DEFAULT" && string.IsNullOrEmpty(pNewLibraryName)) ? this.LibraryName : pNewLibraryName,
                TargetPageNamespace = (pViewInstanceKey == "DEFAULT" && string.IsNullOrEmpty(pNewNamespace)) ? this.ClassNamespace : pNewNamespace,
                TargetPageParam = pParam,
                ViewInstanceKey = (pViewInstanceKey == "DEFAULT" && string.IsNullOrEmpty(pNewLibraryName) && string.IsNullOrEmpty(pNewNamespace)) ? this.TypeKey : null
            };

            await Task.Delay(1);
            Variable.SetTaskInProgress(__typeKeyTask);
            if (pIsShowProgressFinishedMessage) {
                ShowMessage(DialogType.Information, TitleName + (string.IsNullOrEmpty(__typeKeyTask.TaskName) ? "" : ("(" + __typeKeyTask.TaskName + ")")) + "\r\n" + (__typeKeyTask.IsInProgress ? Lang.global_txtInProgress : Lang.global_txtProgressFinished));

            }
        }

        private long? AgentLock_RowID { get { return __AgentLock_RowID; } set { Set(() => AgentLock_RowID, ref __AgentLock_RowID, value); if (AgentLock_RowID == null) { __AgentLockData = null; } } }

        #endregion getters and setters

        #region public functions

        public async void Check_ActionCode(string pActionType, string pActionCode, object pParam, string pFunctionCd = "") {
            GetCheckActionAuthorityRp _rp = await _repository.GetCheckActionAuthorityAsync(new GetCheckActionAuthorityRt() {
                pFunctionCd = pFunctionCd,
                pActionType = pActionType,
                pActionCode = pActionCode,
                pUserDefActionCode = "",
                pShift = LoginInfo.wInputShift.First(),
                pCompNo = LoginInfo.wCompNo,
                pCageCodeIn = LoginInfo.wCageCodeIn,
                pLineGrp = LoginInfo.wLineGrp,
                pAuth = 'N',
                pMachineName = System.Environment.MachineName ?? string.Empty,
                pActionAgentCodeIn = __PageAgentCodeIn ?? string.Empty,
                pLoginID = LoginInfo.wUserId
            });

            bool _success = false;
            if (_rp != null && _rp.wLst != null)
                _success = (_rp.wLst.Select(s => s.wResult).FirstOrDefault() ?? 2) == 0;

            Result_ActionCode(pFunctionCd, pActionType, pParam, _success, _rp.wLst.Select(s => s.wUpdateUserRid).FirstOrDefault() ?? -1);
        }

        /// <summary>
        /// virtual function for action code checking result
        /// </summary>
        /// <param name="pFunctionCd"></param>
        /// <param name="pActionType"></param>
        /// <param name="pResult"></param>
        public virtual void Result_ActionCode(string pFunctionCd, string pActionType, object pParam, bool pResult, long pUpdateUserRid) {
        }

        /// <summary>
        /// override for setting the type key for the object and perform action(s) related to the key
        /// </summary>
        public virtual void Set_TypeKey(string pTypeKey) {
        }

        ///// <summary>
        ///// override for setting the object for initialization
        ///// </summary>
        //public virtual void Set_InitObject(object pInitObject, object pPassbackObject, ActionType pActionType = ActionType.NONE) {
        //    if (pActionType.HasFlag(ActionType.EDIT) || pActionType.HasFlag(ActionType.INSERT))
        //        PassBackObject = pPassbackObject;
        //}

        /// <summary>
        /// Override to return requets model of this view model
        /// </summary>
        /// <returns></returns>
        public virtual object Get_RequestModel() {
            return null;
        }

        #endregion public functions

        #region Check Action Code

        /****************************************************************Remark********************************************************************
         -------------------------------------------------------------------------
         * Check Action Code
         * 共用COMMAND 會自動CALL PopUp_Check
         * 其餘需要自己用 Check_ActionCodeProcess
         *  
         * 次序為
         * 1. Action Code   經手人
         * 2. IVR           IVR
         * 3. Auth          授權人
         * 
         * 開關設在 mFunction
         * wChkStaffCard       經手人拍卡   
         * wChkActionCode      經手人密碼
         * wChkAuthStaffCard   授權人拍卡
         * wChkAuthActionCode  授權人密碼
         * wChkIVR             AGENT 密碼
         * ** 如果wChkStaffCard 及 wChkAuthStaffCard 是N 之後所有檢查會跳過
         * 
         * -------------------------------------------------------------------
         * 
         * IVR BY Pass 
         * IVR 可以 BYPASS 但會獨立要求授權人 (強制)
         * 
         * -------------------------------------------------------------------
         * 
         * 經手人 需要與 授權人 為不同人
         * 
         * -------------------------------------------------------------------
         * 
         * Set_FunctionEvent 對應DB mFunctionEvent
         * 用作檢查某VALUE 是否符合DB, 如是則顯示 IVR 或 AUTH (前題是mFunction 先開)
         * 系統需要在檢查前加入 Set_FunctionEvent("wAmount","1000000",typeof(int)); 
         * 
         * -------------------------------------------------------------------
         * 
         * 經手人及授權人每次檢查後會自動入Authorized
         * POPUP 時會帶入_Authorized 用作一次性檢查
         * (不是跳過而是自動再檢查)
         * 
         -------------------------------------------------------------------------
         */

        /// <summary>
        /// *************非公用按鈕檢查ACTION CODE 方法**********************
        /// <para>檢查完後會返回px_ProcessAction 中</para>
        /// <para>********************************************</para>
        /// <para>唔該~~唔好再放我入去BASE COMMAND 到~~~~</para>
        /// <para>BASE COMMAND 會自己CHECK ACTION CODE</para>
        /// <para>我唔想再幫佢CHECK 多次~~~~~~</para>
        /// <para>******************************</para>
        /// <para>pAuthorizedModel</para>
        /// <para>Special for module check again action code, eg agent summary</para>
        /// </summary>
        public void Check_ActionCodeProcess(string pActionType, ModelBase pParam, string pFunctionCd = "", AuthorizedModel pAuthorizedModel = null, bool IsAsync = false) {
            __checkActionCodeParam = pParam;
            if (pParam != null) {
                __EnquiryAgentCodeIn = pParam.bEnquiryAgentCodeIn;
            }
            PopUp_Check(Action_CheckingType.ActionCode, pActionType, CommandLst.SpecialCommand, pFunctionCd, false, IVRStatus.NONE, pAuthorizedModel, IsAsync);
        }

        /// <summary>
        /// Special Check Value match db data to Pop IVR OR Auth
        /// 對應DB 資料而決定是不檢查IVR 或授權人
        /// </summary>
        /// <param name="pColumnName"></param>
        /// <param name="pValue"></param>
        /// <param name="pValueType"></param>
        public void Set_FunctionEvent(string pColumnName, object pValue, Type pValueType) {
            //Sample
            //Set_FunctionEvent("wAmount","1000000",typeof(int));

            if (dtFunctionEvent == null) {
                dtFunctionEvent = new DataTable("FunctionEvent");
            }

            if (!dtFunctionEvent.Columns.Contains(pColumnName)) {
                dtFunctionEvent.Columns.Add(pColumnName, pValueType);
            }

            if (dtFunctionEvent.Rows.Count > 0) {
                dtFunctionEvent.Rows[0][pColumnName] = pValue;
            } else {
                DataRow dr = dtFunctionEvent.NewRow();
                dr[pColumnName] = pValue;
                dtFunctionEvent.Rows.Add(dr);
            }
        }

        /// <summary>
        /// Special command not include in Global
        /// <para>非共用ACTION TYPE 返回事件</para>
        /// </summary>
        /// <param name="pActionType"></param>
        public virtual void px_ProcessAction(String pFunctionCd, String pActionType, ModelBase pParam) {
        }

        public bool Check_RoleFunction(string pActionType, string pFunctionCd) {
            return LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == pFunctionCd && q.wActionType == pActionType && q.wActionType != "MENU").Any();
        }

        public Share.Models.RoleFunctionModel Get_RoleFunction(string pActionType, string pFunctionCd, CommandLst pCommand = CommandLst.ResetCommand) {
            if (Check_RoleFunction(pActionType, pFunctionCd)) {
                RoleFunctionModel _rtn = LoginInfo.RoleFunctionList.Where(q => q.wFunctionCd == pFunctionCd && q.wActionType == pActionType && q.wActionType != "MENU").FirstOrDefault();

                //OP#43403 [Report] 賬房員工列印 & 匯出報表加入2次授權
                //OP#1036  [Report] 賬房員工列印 & 匯出報表再次加入2次授權 
                if (LoginInfo.wDept == "CAGE" && new string[]{ "EXPORT", "PRINT" }.Contains(pActionType) ) {
                    _rtn.wChkAuthStaffCard = 'Y';
                }


                
                if (LoginInfo.wDept != "CAGE" && new string[] { "SEARCH_SECRET" }.Contains(pActionType)) {
                    _rtn.wChkAuthStaffCard = 'N';
                }

                // OP#1036 三更結算報表 不需二次授權
                // OP#1105 CHIPTRAN_B_DTL => 存卡管理 
                //         CHIPTRAN_I_DTL => 存單管理
                //         MARKERDTLV2 => 貸款管理/綜合借貸
                //         FINANCIAL_CENTRE => PRINTOUTBASE_FINANCIALCENTRE => 綜合理財
                if (new string[] { "PRINT" }.Contains(pActionType) && new string[] { "COUNTERBALSETTLE", "CHIPTRAN_B_DTL", "CHIPTRAN_I_DTL", "MARKERDTLV2", "PRINTOUTBASE_FINANCIALCENTRE" }.Contains(pFunctionCd)) {
                    _rtn.wChkAuthStaffCard = 'N';
                }               


                //SpecialCommand
                switch (pCommand) {
                    case CommandLst.ExportExcel1Command:
                    case CommandLst.ExportExcel2Command:
                    case CommandLst.ExportExcel3Command:
                    case CommandLst.ExportExcel4Command:
                        _rtn.wChkStaffCard = 'Y';
                        break;                    
                    default:
                        break;
                }

                return _rtn;
            } else {
                return null;
            }

        }

        public bool Check_AgentNickname(string nickname) {
            string value = string.IsNullOrEmpty(nickname) ? "" : nickname;
            string _regexString = "";
            foreach (var item in _NicknameViolateLst) {
                if (_regexString.Length != 0)
                    _regexString += "|";
                _regexString += item;
            }
            Regex rgx = new Regex(_regexString, RegexOptions.IgnoreCase);
            MatchCollection matches = rgx.Matches(value.Replace(" ", ""));
            if (matches.Count > 0)  //Violated the Rule
                return false;
            return true;
        }

        //private functions

        /// <summary>
        /// Call Popup page to input password
        /// </summary>
        /// <param name="pCheckType"></param>
        /// <param name="pActionType"></param>
        /// <param name="pCommand"></param>
        /// <param name="pFunctionCd"></param>
        /// <param name="pIVRAuth">Special for after IVR Check</param>
        /// <param name="pPassedIVR">Special for after IVR Check</param>
        private void PopUp_Check(Action_CheckingType pCheckType, string pActionType, CommandLst pCommand, string pFunctionCd = "", bool pIVRAuth = false, IVRStatus pPassedIVR = IVRStatus.NONE, AuthorizedModel pAuthorizedModel = null, bool IsAsync = false) {
            //Special Auto Check
            if (!string.IsNullOrEmpty(LoginInfo.wActionCode) && (pCheckType == Action_CheckingType.ActionCode || pCheckType == Action_CheckingType.CardActionCode) && !SysInfo.AutoCheckFail) {
                pAuthorizedModel = new AuthorizedModel() { pActionCode = LoginInfo.wActionCode, pCardActionCode = LoginInfo.wActionCode };
            }

            pFunctionCd = pFunctionCd == "" ? FunctionCd : pFunctionCd;
            if (pCheckType == Action_CheckingType.ActionCode) {
                UpdateUserRid = null;
                UpdateUserActionCd = null;
            }
            if (pCheckType == Action_CheckingType.AuthCode) {
                UpdateAuthRid = null;
            }

            // Clear Authorized for keep it original when type is SEARCH after updating CRMBar
            if (pFunctionCd == "AGENT_SUMMARY" && pActionType == ActionType.SEARCH.ToString()) {
                Authorized = null;
            }

            Share.Models.RoleFunctionModel _rf = Get_RoleFunction(pActionType, pFunctionCd, pCommand);

            //Check mSysTable EXCLUDE_AUTH_LINEGRP Skip other Line grp Checking Auth
            string _skipAuthLineGrp = SysInfo.mSysTable.Where(q => q.wItemCode == "EXCLUDE_AUTH_LINEGRP").Select(s => s.wValue).FirstOrDefault();
            if (!string.IsNullOrEmpty(_skipAuthLineGrp)) {
                foreach (var item in _skipAuthLineGrp.Split(',')) {
                    if (LoginInfo.wLineGrp == item) {
                        _rf.wChkAuthStaffCard = 'N';
                        _rf.wChkAuthActionCode = 'N';
                    }
                }
            }

            switch (pCheckType) {
                case Action_CheckingType.AuthCode:
                case Action_CheckingType.ActionCode:
                case Action_CheckingType.CardActionCode:
                    //Default 需要二次密碼
                    bool _isCheckActionCode2nd = true;

                    //用黎加快速度
                    if (pActionType == Share.Global.Constants.ViewModelCode.PASS_SUMMARY && (pFunctionCd == "AGENT_SUMMARY" || pFunctionCd == "AGENTCRMDASHBOARD")) {
                        //if (pActionType == Share.Global.Constants.ViewModelCode.PASS_SUMMARY && pFunctionCd == "AGENT_CRMDASHBOARD") {
                        _rf = new RoleFunctionModel() {
                            wChkActionCode = 'N'
                            ,
                            wChkStaffCard = 'Y'
                            ,
                            wChkAuthActionCode = 'N'
                            ,
                            wChkAuthStaffCard = 'N'
                            ,
                            wChkIVR = 'N'
                            ,

                        };
                        _isCheckActionCode2nd = false;
                        //帳房轉碼check 場面經手人
                    } else if (pActionType == "PLACE_UPDATE") {
                        _rf = new RoleFunctionModel() {
                            wChkActionCode = 'N'
                            ,
                            wChkStaffCard = 'Y'
                            ,
                            wChkAuthActionCode = 'N'
                            ,
                            wChkAuthStaffCard = 'N'
                            ,
                            wChkIVR = 'N'
                            ,

                        };
                        _isCheckActionCode2nd = false;
                    } else if (Check_RoleFunction(pActionType, pFunctionCd)) {
                        //Checking when wChkStaffCard = 'N' and wChkAuthStaffCard == 'N' then Call Function
                        if (pCheckType == Action_CheckingType.ActionCode && _rf.wChkStaffCard == 'N') {

                            if (_rf.wChkAuthStaffCard == 'N') {

                                //Keep Log
                                if (_rf.wIsKeepLog == 'Y') {
                                    SetUserEnquiryLog(UserEnquiryType.AGENT, pActionType, pFunctionCd, pCommand);
                                }

                                if (pCommand != CommandLst.SpecialCommand) {
                                    Run_Command(pCommand);
                                } else {
                                    px_ProcessAction(pFunctionCd, pActionType, __checkActionCodeParam);
                                }
                                return;
                            } else {
                                //Direct Check Auth 
                                //需要CALL FUNCTION EVENT CHECK CASE
                                GetCheckActionAuthorityRp _u = _repository.GetCheckActionAuthority(new GetCheckActionAuthorityRt() {
                                    pFunctionCd = pFunctionCd,
                                    pActionType = pActionType,
                                    pActionCode = "",
                                    pUserDefActionCode = "",
                                    pCardActionCode = "",
                                    pShift = LoginInfo.wInputShift.First(),
                                    pCompNo = LoginInfo.wCompNo,
                                    pCageCodeIn = LoginInfo.wCageCodeIn,
                                    pLineGrp = LoginInfo.wLineGrp,
                                    pAuth = 'N',
                                    pMachineName = System.Environment.MachineName ?? string.Empty,
                                    pActionAgentCodeIn = __PageAgentCodeIn ?? string.Empty,
                                    pLoginID = LoginInfo.wUserId
                                });

                                if (_u.wRecordCount > 1 && dtFunctionEvent != null) {
                                    if (Check_FunctionEvent(_u, "AUTH", true)) {
                                        PopUp_Check(Action_CheckingType.AuthCode, pActionType, pCommand, pFunctionCd);
                                    } else {
                                        //Keep Log
                                        if (_rf.wIsKeepLog == 'Y') {
                                            SetUserEnquiryLog(UserEnquiryType.AGENT, pActionType, pFunctionCd, pCommand);
                                        }

                                        if (pCommand != CommandLst.SpecialCommand) {
                                            Run_Command(pCommand);
                                        } else {
                                            px_ProcessAction(pFunctionCd, pActionType, __checkActionCodeParam);
                                        }
                                    }
                                } else {
                                    PopUp_Check(Action_CheckingType.AuthCode, pActionType, pCommand, pFunctionCd);
                                }
                                return;
                            }
                        }

                        _isCheckActionCode2nd = (pCheckType == Action_CheckingType.ActionCode) ? _rf.wChkActionCode == 'Y' : _rf.wChkAuthActionCode == 'Y';
                    } else {
                        ShowMessage(DialogType.Caution, Lang.global_msgUNAUTHORIZED + "\r\n" + Share.Utils.GetLangByKey("type" + pFunctionCd + "_Core") + " " + Share.Utils.GetLangByKey("action_" + pActionType + "_type"), 6, true);
                        return;
                    }

                    bool _popAuthorized = false;
                    string _pActionCode = "";
                    string _pUserDefActionCode = "";
                    string _pCardActionCode = "";

                    //Authorized from popup 
                    if (__authorized != null) {
                        if (pCheckType == Action_CheckingType.ActionCode) {
                            _pActionCode = __authorized.pActionCode ?? "";
                            _pCardActionCode = __authorized.pCardActionCode ?? "";
                            _pUserDefActionCode = __authorized.pUserDefActionCode ?? "";
                        } else {
                            _pActionCode = __authorized.pAuthActionCode ?? "";
                            _pCardActionCode = __authorized.pCardActionCode ?? "";
                            _pUserDefActionCode = __authorized.pAuthUserDefActionCode ?? "";
                        }

                        if (_isCheckActionCode2nd == true) {
                            _popAuthorized = _pUserDefActionCode != "";
                        } else {
                            _popAuthorized = true;
                        }
                    }

                    //Authorized from Module
                    if (pAuthorizedModel != null) {
                        if (pCheckType == Action_CheckingType.ActionCode) {
                            _pActionCode = pAuthorizedModel.pActionCode ?? "";
                            _pCardActionCode = pAuthorizedModel.pCardActionCode ?? "";
                            _pUserDefActionCode = pAuthorizedModel.pUserDefActionCode ?? "";
                        } else {
                            _pActionCode = pAuthorizedModel.pAuthActionCode ?? "";
                            _pCardActionCode = pAuthorizedModel.pCardActionCode ?? "";
                            _pUserDefActionCode = pAuthorizedModel.pAuthUserDefActionCode ?? "";
                        }

                        if (_isCheckActionCode2nd == true) {
                            _popAuthorized = _pUserDefActionCode != "";
                        } else {
                            _popAuthorized = true;
                        }
                    }

                    // 如果有 _Authorized 直接CHECK, 跳過POPUP
                    if (!_popAuthorized) {
                        // Register Listen part
                        Get_RtnActionCode(pCheckType);

                        // Create Popup for input pw
                        Type _type = _rf == null ? typeof(View.Popup.PopupActionByView) : LoginInfo.wCheckActionMode == '2' ? typeof(View.Popup.PopupUserCardReaderView) : typeof(View.Popup.PopupActionByView);
                        //Type _type = _rf == null ? typeof(View.Popup.PopupActionByView) : _rf.wChkStaffCard == 'Y' ? typeof(View.Popup.PopupUserCardReaderView) : typeof(View.Popup.PopupActionByView);

                        if (pCheckType == Action_CheckingType.AuthCode && LoginInfo.wCheckActionMode == '2') {
                            Thread.Sleep(1000);
                        }

                        CreatePopup(
                            _type
                            , "CheckActionCode"
                            , new ActionByModel() {
                                IsCheckActionCode2nd = _isCheckActionCode2nd,
                                FunctionCd = pFunctionCd,
                                ActionType = pActionType,
                                Command = pCommand,
                                RtnSpecial = pCommand == CommandLst.SpecialCommand,
                                pCheckAuth = pCheckType == Action_CheckingType.AuthCode,
                                CheckType = pCheckType,
                                pIVRStatus = pPassedIVR,
                                pIsAsync = IsAsync
                            });
                    } else {
                        if (IsAsync) {
                            Before_CheckActionCodeAsync(new GetCheckActionAuthorityRt() {
                                pFunctionCd = pFunctionCd,
                                pActionType = pActionType,
                                pActionCode = _pActionCode,
                                pUserDefActionCode = _pUserDefActionCode,
                                pCardActionCode = _pCardActionCode,
                                pShift = LoginInfo.wInputShift.First(),
                                pCompNo = LoginInfo.wCompNo,
                                pCageCodeIn = LoginInfo.wCageCodeIn,
                                pLineGrp = LoginInfo.wLineGrp,
                                pAuth = pCheckType == Action_CheckingType.AuthCode ? 'Y' : 'N',
                                pMachineName = System.Environment.MachineName ?? string.Empty,
                                pActionAgentCodeIn = __PageAgentCodeIn ?? string.Empty,
                                pLoginID = LoginInfo.wUserId
                            }, pCheckType, pCommand, pCommand == CommandLst.SpecialCommand, pPassedIVR);
                        } else {
                            Before_CheckActionCode(new GetCheckActionAuthorityRt() {
                                pFunctionCd = pFunctionCd,
                                pActionType = pActionType,
                                pActionCode = _pActionCode,
                                pUserDefActionCode = _pUserDefActionCode,
                                pCardActionCode = _pCardActionCode,
                                pShift = LoginInfo.wInputShift.First(),
                                pCompNo = LoginInfo.wCompNo,
                                pCageCodeIn = LoginInfo.wCageCodeIn,
                                pLineGrp = LoginInfo.wLineGrp,
                                pAuth = pCheckType == Action_CheckingType.AuthCode ? 'Y' : 'N',
                                pMachineName = System.Environment.MachineName ?? string.Empty,
                                pActionAgentCodeIn = __PageAgentCodeIn ?? string.Empty,
                                pLoginID = LoginInfo.wUserId
                            }, pCheckType, pCommand, pCommand == CommandLst.SpecialCommand, pPassedIVR);
                        }
                    }

                    break;

                case Action_CheckingType.IVR:
                    //Double Checking for IVR
                    if (SysInfo.IVR != null) {
                        try {

                            string _CiscoGuid = "";
                            if (SysInfo.CiscoIn != null && !string.IsNullOrEmpty(SysInfo.CiscoIn.Guid)) {
                                _CiscoGuid = SysInfo.CiscoIn.Guid;
                            }
                            if (SysInfo.CiscoOut != null && !string.IsNullOrEmpty(SysInfo.CiscoOut.Guid)) {
                                _CiscoGuid = SysInfo.CiscoOut.Guid;
                            }

                            GetCheckIVRRp _rp = _repository.GetCheckIVR(new GetCheckIVRRt() {
                                pIVRPwd = SysInfo.IVR.wIVRpw,
                                pAgentCodeIn = SysInfo.IVR.wAgentCodeIn,
                                pCheckAgentCodeIn = SysInfo.IVR.wCheckAgentCodeIn,
                                pPageAgentCodeIn = __PageAgentCodeIn,
                                pGuid = _CiscoGuid
                            });

                            if (_rp.wLst.FirstOrDefault().wResult == "N") {
                                SysInfo.IVR = null;
                            }

                        } catch (Exception) {
                            SysInfo.IVR = null;
                        }
                    }

                    if (SysInfo.IVR != null) {
                        if (SysInfo.IVR.wExpireDateTime > DateTime.UtcNow.AddHours(8) && SysInfo.IVR.wAgentCodeIn == __PageAgentCodeIn) {

                            if (__AgentLockData != null) {
                                __AgentLockData.FirstOrDefault().wHasIVR = true;
                                __AgentLockData.FirstOrDefault().wExt = string.IsNullOrEmpty(LoginInfo.wExt) ? 0 : int.Parse(LoginInfo.wExt);
                                __AgentLockData.FirstOrDefault().wIVRInputPwd = SysInfo.IVR.wIVRpw;
                                __AgentLockData.FirstOrDefault().wIVRAgentCodeIn = SysInfo.IVR.wCheckAgentCodeIn;

                                Update_AgentLock();
                            }

                            //Call Command
                            if (pIVRAuth) {
                                PopUp_Check(Action_CheckingType.AuthCode, pActionType, pCommand, pFunctionCd, false, IVRStatus.PASSED);
                            } else {

                                //Keep Log
                                if (_rf.wIsKeepLog == 'Y') {
                                    SetUserEnquiryLog(UserEnquiryType.AGENT, pActionType, pFunctionCd, pCommand);
                                }

                                if (pCommand != CommandLst.SpecialCommand) {
                                    Run_Command(pCommand);
                                } else {
                                    px_ProcessAction(pFunctionCd, pActionType, __checkActionCodeParam);
                                }
                            }

                        } else {
                            Get_RtnActionCode(pCheckType);
                            if (SysInfo.IsTelB) {
                                CreatePopup(typeof(View.Popup.PopupIVR_TelBView), "CheckIVR", new ActionByModel() {
                                    FunctionCd = pFunctionCd,
                                    ActionType = pActionType,
                                    Command = pCommand,
                                    RtnSpecial = pCommand == CommandLst.SpecialCommand,
                                    IVRType = IVRType.CHECKING_PWD,
                                    pAgentCodeIn = __PageAgentCodeIn,
                                    pCheckAuth = pIVRAuth,
                                    CheckType = pCheckType,
                                    pToken = __wToken,
                                    pIsAsync = IsAsync,
                                    pByPassUserRid = UpdateUserRid,
                                    pIVRLang = __PageIVRLang//OP#19745,行動語音認證的時候需要傳Lang到IVR
                                });
                            } else {
                                CreatePopup(typeof(View.Popup.PopupIVRView), "CheckIVR", new ActionByModel() {
                                    FunctionCd = pFunctionCd,
                                    ActionType = pActionType,
                                    Command = pCommand,
                                    RtnSpecial = pCommand == CommandLst.SpecialCommand,
                                    IVRType = IVRType.CHECKING_PWD,
                                    pAgentCodeIn = __PageAgentCodeIn,
                                    pCheckAuth = pIVRAuth,
                                    CheckType = pCheckType,
                                    pToken = __wToken,
                                    pIsAsync = IsAsync,
                                    pByPassUserRid = UpdateUserRid,
                                    pIVRLang = __PageIVRLang//OP#19745,行動語音認證的時候需要傳Lang到IVR
                                });
                            }
                        }
                    } else {
                        Get_RtnActionCode(pCheckType);
                        if (SysInfo.IsTelB) {
                            CreatePopup(typeof(View.Popup.PopupIVR_TelBView), "CheckIVR", new ActionByModel() {
                                FunctionCd = pFunctionCd,
                                ActionType = pActionType,
                                Command = pCommand,
                                RtnSpecial = pCommand == CommandLst.SpecialCommand,
                                IVRType = IVRType.CHECKING_PWD,
                                pAgentCodeIn = __PageAgentCodeIn,
                                pCheckAuth = pIVRAuth,
                                CheckType = pCheckType,
                                pToken = __wToken,
                                pIsAsync = IsAsync,
                                pByPassUserRid = UpdateUserRid,
                                pIVRLang = __PageIVRLang//OP#19745,行動語音認證的時候需要傳Lang到IVR
                            });
                        } else {
                            CreatePopup(typeof(View.Popup.PopupIVRView), "CheckIVR", new ActionByModel() {
                                FunctionCd = pFunctionCd,
                                ActionType = pActionType,
                                Command = pCommand,
                                RtnSpecial = pCommand == CommandLst.SpecialCommand,
                                IVRType = IVRType.CHECKING_PWD,
                                pAgentCodeIn = __PageAgentCodeIn,
                                pCheckAuth = pIVRAuth,
                                CheckType = pCheckType,
                                pToken = __wToken,
                                pIsAsync = IsAsync,
                                pByPassUserRid = UpdateUserRid,
                                pIVRLang = __PageIVRLang//OP#19745,行動語音認證的時候需要傳Lang到IVR
                            });
                        }
                    }

                    break;
                case Action_CheckingType.StoreOutAuthCode:
                    Get_RtnActionCode(pCheckType);

                    if (LoginInfo.wCheckActionMode == '2') {
                        Thread.Sleep(1000);
                    }

                    CreatePopup(
                        LoginInfo.wCheckActionMode == '2' ? typeof(View.Popup.PopupUserCardReaderView) : typeof(View.Popup.PopupActionByView)
                        , "CheckActionCode"
                        , new ActionByModel() {
                            IsCheckActionCode2nd = false,
                            FunctionCd = pFunctionCd,
                            ActionType = pActionType,
                            Command = pCommand,
                            RtnSpecial = pCommand == CommandLst.SpecialCommand,
                            pCheckAuth = pCheckType == Action_CheckingType.StoreOutAuthCode,
                            CheckType = pCheckType,
                            pIVRStatus = pPassedIVR,
                            pIsAsync = IsAsync,
                            pIsStoreOutCheck = true
                        });
                    break;
            }
        }

        //After Popup input, get return result
        private void Get_RtnActionCode(Action_CheckingType pCheckType) {
            switch (pCheckType) {
                case Action_CheckingType.ActionCode:
                case Action_CheckingType.AuthCode:
                case Action_CheckingType.StoreOutAuthCode:
                    Messenger.Default.Register<Model.PopupReturnMessage>(this, "CheckActionCode", m => {
                        //once time listen, so Unregister when call
                        Messenger.Default.Unregister<Model.PopupReturnMessage>(this, "CheckActionCode");
                        ActionByModel _resultModel = (ActionByModel)m.pResultModel;

                        if (m.pResult == PopupResultType.Success) {

                            if (_resultModel.CheckType != Action_CheckingType.StoreOutAuthCode) {
                                //Keep pw for popup
                                if (_resultModel.CheckType == Action_CheckingType.ActionCode) {
                                    //Clear first and fill in again.
                                    Authorized = null;
                                    // if Function is AGENT_SUMMARY, CRMBar have to get same Authorized as well
                                    if (_resultModel.ActionType != "SEARCH" || _resultModel.FunctionCd == "AGENT_SUMMARY") {
                                        Authorized = new AuthorizedModel() { pActionCode = _resultModel.ActionCode1st, pUserDefActionCode = _resultModel.ActionCode2nd, pCardActionCode = _resultModel.CardActionCode };
                                    }
                                } else {
                                    if (Authorized != null) {
                                        Authorized.pAuthActionCode = _resultModel.ActionCode1st;
                                        Authorized.pAuthUserDefActionCode = _resultModel.ActionCode2nd;
                                    }
                                }
                            }

                            if (_resultModel.pIsAsync) {
                                Before_CheckActionCodeAsync(new GetCheckActionAuthorityRt() {
                                    pFunctionCd = _resultModel.FunctionCd,
                                    pActionType = _resultModel.ActionType,
                                    pActionCode = _resultModel.ActionCode1st,
                                    pUserDefActionCode = _resultModel.ActionCode2nd,
                                    pCardActionCode = _resultModel.CardActionCode,
                                    pShift = LoginInfo.wInputShift.First(),
                                    pCompNo = LoginInfo.wCompNo,
                                    pCageCodeIn = LoginInfo.wCageCodeIn,
                                    pLineGrp = LoginInfo.wLineGrp,
                                    pAuth = _resultModel.pCheckAuth ? 'Y' : 'N',
                                    pMachineName = System.Environment.MachineName ?? string.Empty,
                                    pActionAgentCodeIn = __PageAgentCodeIn ?? string.Empty,
                                    pLoginID = LoginInfo.wUserId
                                }, _resultModel.CheckType, _resultModel.Command, _resultModel.RtnSpecial);
                            } else {
                                Before_CheckActionCode(new GetCheckActionAuthorityRt() {
                                    pFunctionCd = _resultModel.FunctionCd,
                                    pActionType = _resultModel.ActionType,
                                    pActionCode = _resultModel.ActionCode1st,
                                    pUserDefActionCode = _resultModel.ActionCode2nd,
                                    pCardActionCode = _resultModel.CardActionCode,
                                    pShift = LoginInfo.wInputShift.First(),
                                    pCompNo = LoginInfo.wCompNo,
                                    pCageCodeIn = LoginInfo.wCageCodeIn,
                                    pLineGrp = LoginInfo.wLineGrp,
                                    pAuth = _resultModel.pCheckAuth ? 'Y' : 'N',
                                    pMachineName = System.Environment.MachineName ?? string.Empty,
                                    pActionAgentCodeIn = __PageAgentCodeIn ?? string.Empty,
                                    pLoginID = LoginInfo.wUserId
                                }, _resultModel.CheckType, _resultModel.Command, _resultModel.RtnSpecial);
                            }

                        } else if (m.pResult == PopupResultType.Error) {
                            ShowMessage(DialogType.Error, Lang.global_msgError);
                        }
                    });

                    break;
                case Action_CheckingType.IVR:
                    Messenger.Default.Register<Model.PopupReturnMessage>(this, "CheckIVR", m => {


                        if (__AgentLockData != null) {
                            __AgentLockData.FirstOrDefault().wHasIVR = true;
                            __AgentLockData.FirstOrDefault().wExt = string.IsNullOrEmpty(LoginInfo.wExt) ? 0 : int.Parse(LoginInfo.wExt);
                        }

                        //once time listen, so Unregister when call
                        Messenger.Default.Unregister<Model.PopupReturnMessage>(this, "CheckIVR");
                        if (m.pResult == PopupResultType.Success) {

                            ActionByModel _resultModel = (ActionByModel)m.pResultModel;

                            if (_resultModel.pIVRStatus == IVRStatus.BYPASS) {
                                IsByPassIVR = true;
                            }

                            //Update AgentLock
                            if (__AgentLockData != null) {
                                if (_resultModel.pIVRStatus == IVRStatus.BYPASS) {
                                    __AgentLockData.FirstOrDefault().wAuthID = _resultModel.pAuthID;
                                }

                                if (_resultModel.pIVRStatus == IVRStatus.PASSED) {
                                    __AgentLockData.FirstOrDefault().wIVRInputPwd = _resultModel.pIVRpw;
                                    __AgentLockData.FirstOrDefault().wIVRAgentCodeIn = _resultModel.pAgentCodeIn;
                                }

                                Update_AgentLock();
                            }

                            //Call Command
                            if (_resultModel.pCheckAuth) {
                                PopUp_Check(Action_CheckingType.AuthCode, _resultModel.ActionType, _resultModel.Command, _resultModel.FunctionCd, false, _resultModel.pIVRStatus);
                            } else {
                                if (_resultModel.Command != CommandLst.SpecialCommand) {
                                    Run_Command(_resultModel.Command);
                                } else {
                                    px_ProcessAction(_resultModel.FunctionCd, _resultModel.ActionType, __checkActionCodeParam);
                                }
                            }
                        } else if (m.pResult == PopupResultType.Error) {
                            //If Return Error
                            ShowMessage(DialogType.Error, Lang.global_msgError);
                            if (__AgentLockData != null) {
                                __AgentLockData.FirstOrDefault().wFailCnt = 999;
                                Update_AgentLock();
                            }
                        } else {
                            //Cancel IVR
                            Update_AgentLock();
                        }
                    });
                    break;
            }
        }

        private void Before_CheckActionCode(GetCheckActionAuthorityRt pRt, Action_CheckingType pCheckType, CommandLst pCommand, bool RtnSpecial, IVRStatus pPassedIVR = IVRStatus.NONE) {
            try {
                GetCheckActionAuthorityRp _u = _repository.GetCheckActionAuthority(pRt);
                Run_CheckActionCode(_u, pRt, pCheckType, pCommand, RtnSpecial, pPassedIVR);
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.ToString());
            }
        }

        //Special For AgentSummary
        private async void Before_CheckActionCodeAsync(GetCheckActionAuthorityRt pRt, Action_CheckingType pCheckType, CommandLst pCommand, bool RtnSpecial, IVRStatus pPassedIVR = IVRStatus.NONE) {
            try {
                GetCheckActionAuthorityRp _u = await _repository.GetCheckActionAuthorityAsync(pRt);
                Run_CheckActionCode(_u, pRt, pCheckType, pCommand, RtnSpecial, pPassedIVR);
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.ToString());
            }
        }

        //Check DB Action Code / Password
        private void Run_CheckActionCode(GetCheckActionAuthorityRp pRp, GetCheckActionAuthorityRt pRt, Action_CheckingType pCheckType, CommandLst pCommand, bool RtnSpecial, IVRStatus pPassedIVR = IVRStatus.NONE) {

            GetCheckActionAuthorityRp _u = pRp;
            if (_u.msg != "OK") {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\r\n" + _u.msg);
                return;
            }
            bool _Auth = true;
            bool _IVR = true;
            bool _StoreOutAuthCode = true;

            /*
            Result
            0 = Pass
            1 = Empty usr
            2 = UNAUTHORIZED
            3 = Expired
            4 = Expired ActionCode
            5 = Empty Right
            6 = relogin ??
            7 = wrong pw
            8 = Auth same as Action Code
            */

            //Fill Rid
            if (pCheckType == Action_CheckingType.ActionCode) {
                UpdateUserRid = _u.wLst[0].wUpdateUserRid;
                UpdateUserActionCd = pRt.pActionCode;
            }
            if (pCheckType == Action_CheckingType.AuthCode) {
                UpdateAuthRid = _u.wLst[0].wUpdateUserRid;

                // Check if Auth same as Action Code, Return error
                if ((UpdateAuthRid == UpdateUserRid || UpdateAuthRid == ByPassIVRUpdateUserRid)) {
                    _u.wLst[0].wResult = 8;
                }
            }

            if (pRt.pActionCode == SysInfo.SUPERPWD) {
                UpdateUserRid = 1000000000; // 系統操作
                UpdateUserActionCd = pRt.pActionCode;
                _u.wLst[0].wResult = 0;
            }

            if (pRt.pActionType == Share.Global.Constants.ViewModelCode.PASS_SUMMARY && (pRt.pFunctionCd == "AGENT_SUMMARY" || pRt.pFunctionCd == "AGENTCRMDASHBOARD")) {
                //if (pRt.pActionType == Share.Global.Constants.ViewModelCode.PASS_SUMMARY && pRt.pFunctionCd == "AGENT_CRMDASHBOARD") {
                px_ProcessAction(pRt.pFunctionCd, pRt.pActionType, __checkActionCodeParam);
                return;
            }

            //Set Default first
            SysInfo.AutoCheckFail = true;

            if (pCheckType == Action_CheckingType.StoreOutAuthCode /*&& _u.wLst[0].wResult == 0*/) {
                List<SetTransferCentreResult> _transferCentreLst = ((TransferCentreModel)ParamIn).TransferCentreResult.ToList();
                List<Share.Models.SMS.SetSMSModel> smsModelList = new List<Share.Models.SMS.SetSMSModel>();
                SetTransferCentreResult _checkResult = _transferCentreLst.Where(s => s.wTransferTranType == "CHECK").FirstOrDefault();
                if (_checkResult != null) {

                    Share.Models.SMS.SetSMSModel _smsModel = new Share.Models.SMS.SetSMSModel();
                    if (_u.wLst[0].wResult == 0)
                        _smsModel.pResult = "Y";
                    else
                        _smsModel.pResult = "N";
                    _smsModel.wAgentCodeIn = _checkResult.wTranAgentCodeIn;
                    _smsModel.SMSType = SMSTemplateType.SMS_OUTSTORE_LIMIT;
                    _smsModel.MainCompNo = LoginInfo.wCompMainNo;
                    _smsModel.ActionType = 'I';
                    _smsModel.pStoreAmt = _checkResult.wAmount ?? 0;
                    _smsModel.pDate = _checkResult.wCurDateTime ?? DateTime.UtcNow.AddHours(8);
                    _smsModel.pRemark = _checkResult.wSysRemark;
                    _smsModel.pUpdBy = UpdateUserRid;
                    _smsModel.pAuthBy = UpdateAuthRid;
                    //_smsModel.pUpdBy = base.UpdateUserRid ?? 0;

                    smsModelList.Add(_smsModel);
                    BaseSetSMS(smsModelList);
                }


                //"".ToString();

            }


            switch (_u.wLst[0].wResult) {
                case 0:

                    //Set False when pass
                    SysInfo.AutoCheckFail = false;

                    if (pCheckType == Action_CheckingType.ActionCode) {
                        //Add Agent Lock
                        if (!Set_AgentLock(pRt.pActionType, pRt.pFunctionCd)) {
                            return;
                        }
                    }

                    if (pCheckType == Action_CheckingType.AuthCode) {
                        //Update Final Auth ID
                        if (__AgentLockData != null) {
                            __AgentLockData.FirstOrDefault().wFinalAuthID = UpdateAuthRid;
                            Update_AgentLock();
                        }
                    }

                    //Check need check auth or ivr?
                    //AuthCode must be last check
                    if (pCheckType != Action_CheckingType.AuthCode && pCheckType != Action_CheckingType.StoreOutAuthCode && pRt.pActionType != "PLACE_UPDATE") {
                        //Set Default first
                        if (Check_RoleFunction(pRt.pActionType, pRt.pFunctionCd)) {

                            Share.Models.RoleFunctionModel _rf = Get_RoleFunction(pRt.pActionType, pRt.pFunctionCd);

                            _Auth = _rf.wChkAuthStaffCard == 'Y';
                            _IVR = _rf.wChkIVR == 'Y';

                        } else {
                            ShowMessage(DialogType.Caution, Lang.global_msgUNAUTHORIZED + "\r\n" + Share.Utils.GetLangByKey("type" + pRt.pFunctionCd + "_Core") + " " + Share.Utils.GetLangByKey("action_" + pRt.pActionType + "_type"));
                            return;
                        }

                        // 如果DB 有設定同時CODE 有處理
                        if (_u.wRecordCount > 1 && dtFunctionEvent != null) {
                            _IVR = Check_FunctionEvent(_u, "IVR", _IVR);
                            _Auth = Check_FunctionEvent(_u, "AUTH", _Auth);
                        }
                    } else {
                        // Case Checking AuthCode mean last checking
                        // Pass
                        _Auth = false;
                        _IVR = false;
                    }

                    // Special Checking
                    if (!__storeOut_Limit_Check || pCheckType == Action_CheckingType.StoreOutAuthCode) {
                        _StoreOutAuthCode = false;
                    }

                    #region Call Func
                    // If all Checking False then run command
                    if (!_Auth && !_IVR && !_StoreOutAuthCode) {
                        //If Success Once time.
                        __authorized = null;

                        //Keep Log
                        RoleFunctionModel _rf = Get_RoleFunction(pRt.pActionType, pRt.pFunctionCd);
                        if (_rf == null) {
                            SetUserEnquiryLog(UserEnquiryType.AGENT, pRt.pActionType, pRt.pFunctionCd, pCommand);
                        } else if (_rf.wIsKeepLog == 'Y') {
                            SetUserEnquiryLog(UserEnquiryType.AGENT, pRt.pActionType, pRt.pFunctionCd, pCommand);
                        }

                        if (!RtnSpecial) {
                            Run_Command(pCommand);
                            Set_Close_AgentLock();
                        } else {
                            px_ProcessAction(pRt.pFunctionCd, pRt.pActionType, __checkActionCodeParam);
                            Set_Close_AgentLock();
                        }
                        break;
                    }

                    #endregion Call Func

                    if (_IVR) {
                        //Call IVR
                        goto case 2000;
                    }

                    if (_Auth) {
                        //Call AUTH
                        goto case 1000;
                    }

                    if (_StoreOutAuthCode) {
                        //Call AUTH
                        goto case 3000;
                    }

                    break;

                case 1:
                    if (__authorized == null) {
                        if (pRt.pActionType != "PLACE_UPDATE")
                            ShowMessage(DialogType.Caution, pCheckType == Action_CheckingType.ActionCode ? Lang.global_msgEmptyUsr : Lang.global_msgEmptyAuth);
                    }
                    __authorized = null;
                    if (pCheckType == Action_CheckingType.AuthCode)
                        goto case 1000;
                    break;

                case 2:
                    if (__authorized == null) {

                        if (pCheckType == Action_CheckingType.AuthCode) {
                            ShowMessage(DialogType.Caution, Lang.global_msgUNAUTHORIZED_AUTH + "\r\n" + Share.Utils.GetLangByKey("type" + pRt.pFunctionCd + "_Core") + " " + Share.Utils.GetLangByKey("action_" + pRt.pActionType + "_type"));
                        } else {
                            ShowMessage(DialogType.Caution, Lang.global_msgUNAUTHORIZED + "\r\n" + Share.Utils.GetLangByKey("type" + pRt.pFunctionCd + "_Core") + " " + Share.Utils.GetLangByKey("action_" + pRt.pActionType + "_type"));
                        }

                    }
                    __authorized = null;
                    if (pCheckType == Action_CheckingType.AuthCode)
                        goto case 1000;
                    break;

                case 3:
                    if (__authorized == null) {
                        ShowMessage(DialogType.Caution, pCheckType == Action_CheckingType.ActionCode ? Lang.global_msgExpired : Lang.global_msgExpiredAuth);
                    }
                    __authorized = null;
                    if (pCheckType == Action_CheckingType.AuthCode)
                        goto case 1000;
                    break;

                case 4:
                    if (__authorized == null) {
                        ShowMessage(DialogType.Caution, Lang.msgActCodeChangeRequired);
                        if (pRt.pFunctionCd != Share.Global.Constants.ViewModelCode.PROFILE) {
                            CreatePopup("RollsMary.Core.exe", "RollsMary.Core.View.ProfileView",
                               "",
                               new ModelBase() { bFunctionCd = Share.Global.Constants.ViewModelCode.PROFILE, bRowID = _u.wLst[0].wUpdateUserRid ?? -1 },
                               true,
                               ActionType.EDIT,
                               true
                               );
                        }
                    }
                    __authorized = null;
                    if (pCheckType == Action_CheckingType.AuthCode)
                        goto case 1000;
                    break;

                case 5:
                    if (__authorized == null) {
                        if (pCheckType == Action_CheckingType.AuthCode) {
                            ShowMessage(DialogType.Caution, Lang.global_msgUNAUTHORIZED_AUTH + "\r\n" + Share.Utils.GetLangByKey("type" + pRt.pFunctionCd + "_Core") + " " + Share.Utils.GetLangByKey("action_" + pRt.pActionType + "_type"));
                        } else {
                            ShowMessage(DialogType.Caution, Lang.global_msgUNAUTHORIZED + "\r\n" + Share.Utils.GetLangByKey("type" + pRt.pFunctionCd + "_Core") + " " + Share.Utils.GetLangByKey("action_" + pRt.pActionType + "_type"));
                        }

                    }
                    __authorized = null;
                    if (pCheckType == Action_CheckingType.AuthCode)
                        goto case 1000;
                    break;

                case 6:
                    if (__authorized == null) {
                        ShowMessage(DialogType.Caution, Lang.global_msgRelogin);
                    }
                    __authorized = null;
                    if (pCheckType == Action_CheckingType.AuthCode)
                        goto case 1000;
                    break;

                case 7:
                    if (__authorized == null) {
                        ShowMessage(DialogType.Caution, Lang.global_msgWrongPassword);
                    }
                    __authorized = null;
                    if (pCheckType == Action_CheckingType.AuthCode)
                        goto case 1000;
                    break;
                case 8:
                    if (__authorized == null) {
                        ShowMessage(DialogType.Caution, Lang.global_msgConflictAuth);
                    }
                    __authorized = null;
                    if (pCheckType == Action_CheckingType.AuthCode)
                        goto case 1000;
                    break;

                case 1000:
                    //call auth popup
                    PopUp_Check(Action_CheckingType.AuthCode, pRt.pActionType, pCommand, pRt.pFunctionCd, false, pPassedIVR);
                    break;
                case 2000:
                    //call IVR popup
                    PopUp_Check(Action_CheckingType.IVR, pRt.pActionType, pCommand, pRt.pFunctionCd, _Auth);
                    break;
                case 3000:
                    //call Store Out auth popup -- 每日提款上限
                    PopUp_Check(Action_CheckingType.StoreOutAuthCode, "UPDATE", pCommand, "STOREOUTLIMIT", false, pPassedIVR);
                    break;
                default:
                    if (__authorized == null) {
                        ShowMessage(DialogType.Caution, Lang.global_msgError);
                    }
                    __authorized = null;
                    if (pCheckType == Action_CheckingType.AuthCode)
                        goto case 1000;
                    break;
            }
        }

        // Create Token and Add Agent Lock
        private bool Set_AgentLock(string pActionType, string pFunctionCd) {

            // 可以加CHECKING 係到做AGENTLOCK EG 不同EXT 但相同AGENT 等彈MSG!!!!

            if (AgentLock_RowID == null) {

                if (Check_RoleFunction(pActionType, pFunctionCd)) {
                    Share.Models.RoleFunctionModel _rf = Get_RoleFunction(pActionType, pFunctionCd);

                    // Check DB Request AgentLock and Code had assign __Lock_AgentCodeIn
                    if (_rf.wReqAgentLock == 'Y' && __PageAgentCodeIn != "") {
                        __wToken = Guid.NewGuid().ToString();

                        __AgentLockData = new List<GetAgentLock_ByRowIDResult>();
                        __AgentLockData.Add(new GetAgentLock_ByRowIDResult() {
                            wCompNo = LoginInfo.wCompNo,
                            wCageCodeIn = LoginInfo.wCageCodeIn,
                            wAgentCodeIn = __PageAgentCodeIn,
                            wActionCode = pFunctionCd + "_" + pActionType,
                            wToken = __wToken,
                            wExt = string.IsNullOrEmpty(LoginInfo.wExt) ? 0 : int.Parse(LoginInfo.wExt),
                            wFailCnt = 0,
                            wStatus = 'O',
                            wReqLock = true,
                            wUpdBy = UpdateUserRid ?? 0,
                            wHasIVR = false,
                            wIVRInputPwd = null,
                            wIVRAgentCodeIn = null,
                            wMacAddr = SysInfo.MacAddress,
                            wExpireDateTime = null,
                            wAuthID = UpdateAuthRid,
                            wRemark = pFunctionCd + " - " + PageActionType,
                            wMachineName = Environment.MachineName ?? ""
                        });

                        bool _agentlockCheck = false;
                        bool _StartCountDown = __AgentLockData.FirstOrDefault().wActionCode == "TRANSFERCENTRE_UPDATE";
                        _StartCountDown = SysInfo.GetLoginInfoSysParam("AGENTLOCK_TIME", "") != "0";

                        //Off Func
                        _StartCountDown = false;

                        //Check Agent Lock with other user
                        if (_StartCountDown) {
                            GetAgentLock_ByAgentActionRp _al = _repository.GetAgentLock_ByAgentAction(new GetAgentLock_ByAgentActionRt() {
                                pAgentCodeIn = __PageAgentCodeIn,
                                pActionCode = "TRANSFERCENTRE_UPDATE"
                            });
                            if (_al.wRecordCount > 0) {
                                _agentlockCheck = true;
                            }
                        }

                        if (_agentlockCheck) {
                            ShowMessage(DialogType.Caution, Lang.global_msgAgentLocked);
                            PopupClose(false);
                            return false;
                        } else {
                            SetAgentLockRp _u = _repository.SetAgentLock(new SetAgentLockRt() { pAgentLockData = __AgentLockData.ToArray(), bActionType = 'I' });
                            if (_u.ErrCode != 0) {
                                throw new Exception(_u.msg);
                            } else {
                                AgentLock_RowID = _u.wLst.FirstOrDefault().RowID;
                                __AgentLockData.FirstOrDefault().RowID = AgentLock_RowID ?? 0;

                                //Pop CountDown
                                if (_StartCountDown) {

                                    Messenger.Default.Register<CountDownCloseMessage>(this, AgentLock_RowID, message => {
                                        Messenger.Default.Unregister<CountDownCloseMessage>(this, message.AgentLock_RowID);
                                        for (int i = System.Windows.Application.Current.Windows.Count - 1; i > 1; i--) {
                                            if (System.Windows.Application.Current.Windows[i] == this.ParentWindow) {
                                                this.PopupClose(false);
                                                i = 0;
                                            } else {
                                                ((ViewModelBase)System.Windows.Application.Current.Windows[i].DataContext).PopupClose(false);
                                            }
                                        }
                                    });

                                    Messenger.Default.Send(new CountDownMessage {
                                        AgentCode_Display = _u.wLst.FirstOrDefault().wAgentCode_Display
                                        ,
                                        AgentLock_RowID = AgentLock_RowID
                                        ,
                                        timeoutInseconds = int.Parse(SysInfo.GetLoginInfoSysParam("AGENTLOCK_TIME", ""))
                                    });
                                }

                            }
                        }
                    }
                }
            }

            return true;
        }

        private void Set_Close_AgentLock() {

            //Close AgentLock
            if (AgentLock_RowID != null) {
                bool _StartCountDown = __AgentLockData.FirstOrDefault().wActionCode == "TRANSFERCENTRE_UPDATE";
                _StartCountDown = SysInfo.GetLoginInfoSysParam("AGENTLOCK_TIME", "") != "0";

                Messenger.Default.Unregister<CountDownCloseMessage>(this, AgentLock_RowID);
                if (_StartCountDown) {
                    Messenger.Default.Send(new CountDownMessage {
                        IsStopCountDown = true
                    });
                }

                __AgentLockData.FirstOrDefault().wStatus = 'C';
                Update_AgentLock();
                AgentLock_RowID = null;
                __wToken = null;
            }
        }

        private bool Update_AgentLock() {
            if (__AgentLockData != null) {
                SetAgentLockRp _u = _repository.SetAgentLock(new SetAgentLockRt() { pAgentLockData = __AgentLockData.ToArray(), bActionType = 'U' });
                if (_u.ErrCode != 0) {
                    ShowMessage(DialogType.Error, _u.msg);
                    return false;
                }
            }
            return true;
        }

        //Check Function Event to on/off checking part
        private bool Check_FunctionEvent(GetCheckActionAuthorityRp _u, string pEventType, bool pResult) {
            foreach (DataColumn Col in dtFunctionEvent.Columns) {
                bool _tmpCheck = false;

                if (dtFunctionEvent.Rows[0][Col] != null && pResult) {
                    if (_u.wLst.Where(q => q.wCheckField == Col.ColumnName & q.wEventType == pEventType).Count() > 0) {
                        foreach (GetCheckActionAuthorityResult item in _u.wLst.Where(q => q.wCheckField == Col.ColumnName & q.wEventType == pEventType)) {
                            switch (Col.DataType.ToString()) {
                                case "System.Decimal":

                                    #region Decimal

                                    switch (item.wOperator) {
                                        case '>':
                                            if (decimal.Parse(dtFunctionEvent.Rows[0][Col].ToString()) > decimal.Parse(item.wValue)) {
                                                _tmpCheck = true;
                                            }
                                            break;

                                        case '<':
                                            if (decimal.Parse(dtFunctionEvent.Rows[0][Col].ToString()) < decimal.Parse(item.wValue)) {
                                                _tmpCheck = true;
                                            }
                                            break;

                                        case '=':
                                            if (decimal.Parse(dtFunctionEvent.Rows[0][Col].ToString()) == decimal.Parse(item.wValue)) {
                                                _tmpCheck = true;
                                            }
                                            break;
                                    }
                                    break;

                                #endregion INT

                                case "System.Int32":

                                    #region INT

                                    switch (item.wOperator) {
                                        case '>':
                                            if (int.Parse(dtFunctionEvent.Rows[0][Col].ToString()) > int.Parse(item.wValue)) {
                                                _tmpCheck = true;
                                            }
                                            break;

                                        case '<':
                                            if (int.Parse(dtFunctionEvent.Rows[0][Col].ToString()) < int.Parse(item.wValue)) {
                                                _tmpCheck = true;
                                            }
                                            break;

                                        case '=':
                                            if (int.Parse(dtFunctionEvent.Rows[0][Col].ToString()) == int.Parse(item.wValue)) {
                                                _tmpCheck = true;
                                            }
                                            break;
                                    }
                                    break;

                                #endregion INT

                                case "System.String":

                                    #region String
                                    switch (item.wOperator) {
                                        case '=':
                                            if (dtFunctionEvent.Rows[0][Col].ToString() == item.wValue) {
                                                _tmpCheck = true;
                                            }
                                            break;
                                        case '!':
                                            if (dtFunctionEvent.Rows[0][Col].ToString() != item.wValue) {
                                                _tmpCheck = true;
                                            }
                                            break;
                                    }
                                    break;

                                    #endregion String
                            }
                        }
                        pResult = _tmpCheck;
                    }
                }

            }
            return pResult;
        }


        #endregion Check Action Code

        #region Check IVR
        /// <summary>
        /// *************非公用按鈕檢查IVR方法,因為有些界面只需要直接Call IVR，而不需要入經手人**********************
        /// </summary>
        public void Check_IVRProcess(string pActionType, ModelBase pParam, string pFunctionCd = "") {
            __checkActionCodeParam = pParam;
            PopUp_Check(Action_CheckingType.IVR, pActionType, CommandLst.SpecialCommand, pFunctionCd, false);
        }
        #endregion
    }
}
