using CRM.Agent.AgentService;
using CRM.Agent.Helper;
using CRM.Agent.Service;
using CRM.Share.Global.Constants;
using CRM.Share.ViewModel;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;

namespace CRM.Agent.ViewModel {
    public class AlterationOfShareDtlViewModel : ViewModelBase {

        #region CleanUp
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (__ucAgentVM != null) {
                __ucAgentVM.Cleanup();
            }
            if (__ucUpdatedbyVM != null) {
                __ucUpdatedbyVM.Cleanup();
            }
            base.Cleanup();
            /***************** 一定要加 ************************************/
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AlterationOfShareDtlViewModel>(TypeKey);
            /**************************************************************/
        }
        #endregion

        #region private properties
        private IAgentRepository __repository;
        private GetAlterationOfShareResult _oldAlterationOfShareResult;
        #endregion private properties

        #region Data Binding Property
        private List<Option> __actionLst;
        public List<Option> ActionLst {
            get { return this.__actionLst; }
            set {
                Set(() => ActionLst, ref __actionLst, value);
                RaisePropertyChanged("ActionLst");
            }
        }

        private ObservableCollection<Option> __usrLst;
        public ObservableCollection<Option> UsrLst {
            get { return this.__usrLst; }
            set {
                Set(() => UsrLst, ref __usrLst, value);
                RaisePropertyChanged("UsrLst");
            }
        }

        private UcUpdatedbyViewModel __ucUpdatedbyVM;
        public UcUpdatedbyViewModel UcUpdatedbyVM {
            get {
                //Load when using control
                if (__ucUpdatedbyVM == null) {
                    __ucUpdatedbyVM = new UcUpdatedbyViewModel();
                }
                return __ucUpdatedbyVM;
            }
        }

        private GetAlterationOfShareResult __alterationOfShareResult;
        public GetAlterationOfShareResult AlterationOfShareResult {
            get { return __alterationOfShareResult; }
            set {
                Set(() => AlterationOfShareResult, ref __alterationOfShareResult, value);
                RaisePropertyChanged("AlterationOfShareResult");
            }
        }

        private List<Option> __regionLst;
        public List<Option> RegionLst {
            get { return this.__regionLst; }
            set {
                Set(() => RegionLst, ref __regionLst, value);
                RaisePropertyChanged("RegionLst");
            }
        }

        private List<Option> __currencyLst;
        public List<Option> CurrencyLst {
            get { return this.__currencyLst; }
            set {
                Set(() => CurrencyLst, ref __currencyLst, value);
            }
        }

        private bool __isActive;
        public bool IsActive {
            get { return __isActive; }
            set {
                Set(() => IsActive, ref __isActive, value);
                RaisePropertyChanged("IsActive");
            }
        }

        private ObservableCollection<Option> _statusLst;
        public ObservableCollection<Option> StatusLst {
            get { return this._statusLst; }
            set {
                Set(() => StatusLst, ref _statusLst, value);
                RaisePropertyChanged("StatusLst");
            }
        }

        private UcAgentViewModel __ucAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__ucAgentVM == null) {
                    __ucAgentVM = new UcAgentViewModel(this.FunctionCd);
                    __ucAgentVM.wAgentCodeText = Lang.wAgentCodeIn;
                    __ucAgentVM.IsShowAgentRemark = false;
                    __ucAgentVM.VisAgentCodeText = System.Windows.Visibility.Collapsed;
                }
                return __ucAgentVM;
            }
        }
        #endregion

        public AlterationOfShareDtlViewModel(IAgentRepository pRepository) {
            __repository = pRepository;
        }

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.ALTERATIONOFSHAREDTL;
            ModuleTitle = "ALTERATIONOFSHAREDTL";
            TitleName = Lang.typeALTERATIONOFSHAREDTL_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            _oldAlterationOfShareResult = new GetAlterationOfShareResult();
            GetAlterationOfShareResult _result = ParamIn.bData as GetAlterationOfShareResult;
            LoadUserList();
            Set_CommandEnable(CommandLst.SearchCommand, false);
            Set_CommandEnable(CommandLst.ResetCommand, false);
            Set_CommandEnable(CommandLst.AddCommand, false);
            Set_CommandEnable(CommandLst.DelCommand, false);
            //Set_CommandEnable(CommandLst.SaveCommand, true);
            LoadDropDown();
            IsActive = true;
            AlterationOfShareResult = new GetAlterationOfShareResult();
            if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                AlterationOfShareResult = new GetAlterationOfShareResult();
                AlterationOfShareResult.wDate = DateTime.Now;
                AlterationOfShareResult.wCurrCode = "HKD";
                AlterationOfShareResult.wStatus = 'A';
                _oldAlterationOfShareResult.wDate = AlterationOfShareResult.wDate;
                _oldAlterationOfShareResult.wCurrCode = AlterationOfShareResult.wCurrCode;
            } else if (ParamIn.bActionType.Equals(ActionType.UPDATE)) {
                _oldAlterationOfShareResult = (GetAlterationOfShareResult)RollsMary.Share.Utils.CloneObject(ParamIn.bData);
                if (_result.wStatus.Equals((char)Status.Terminate)) {
                    IsActive = false;
                    Set_CommandEnable(CommandLst.ResetCommand, false);
                }

                AlterationOfShareResult.wHandler = _result.wHandler;
                AlterationOfShareResult.RowID = _result.RowID;
                AlterationOfShareResult.wDate = _result.wDate;
                AlterationOfShareResult.wCurrCode = _result.wCurrCode;
                AlterationOfShareResult.wStatus = _result.wStatus;
                AlterationOfShareResult.wCrtBy = _result.wCrtBy;
                AlterationOfShareResult.wUpdBy = _result.wUpdBy;
                AlterationOfShareResult.wRegionCode = _result.wRegionCode;
                AlterationOfShareResult.wCurrCode = _result.wCurrCode;
                AlterationOfShareResult.wActionCode = _result.wActionCode;
                AlterationOfShareResult.wNumberOfSharesChanged = _result.wNumberOfSharesChanged;
                AlterationOfShareResult.wCurrentShares = _result.wCurrentShares;
                AlterationOfShareResult.wReasonOfAlteration = _result.wReasonOfAlteration;
                AlterationOfShareResult.wAgentCodeIn = _result.wAgentCodeIn;
                TitleName = AlterationOfShareResult.wDate.ToShortDateString() + '-' + _result.wAgentName;
                UcUpdatedbyVM.wUpdByCName = _result.wUpdByCName;
                UcUpdatedbyVM.wCreatedByCName = _result.wCreatedByCName;

                UcUpdatedbyVM.IsShow = true;
                if (!string.IsNullOrEmpty(AlterationOfShareResult.wAgentCodeIn)) {
                    GetAgentAuthList_ByAgentCodeInForPassengerRp objDetails = __repository.GetAgentAuthList_ByAgentCodeInForPassenger_Agent(new GetAgentAuthList_ByAgentCodeInForPassengerRt() { pAgentCodeIn = AlterationOfShareResult.wAgentCodeIn, pwType = "", pwStatus = ' ', bIp = LoginInfo.wCurrentIp });
                    if (objDetails.msg.Equals("OK") && objDetails.wRecordCount > 0 && objDetails.wLst != null && objDetails.wLst.Length > 0) {
                        UcAgentVM.IncludeTerminate = "Y";
                        UcAgentVM.wAgentCodeIn = objDetails.wLst[0].wAgentCodeIn;
                        UcAgentVM.wAgentCName = objDetails.wLst[0].wCName;
                        UcAgentVM.wAgentCode = objDetails.wLst[0].wAgentCode;
                        UcAgentVM.IncludeTerminate = string.Empty;
                    }
                }
            }
            base.Preload();
        }

        #region Command
        public override bool Before_SaveCommand() {
            if (!ValidateAlterationOfShare()) {
                return false;
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            try {
                AlterationOfShareResult.wAgentCodeIn = UcAgentVM.wAgentCodeIn;
                if (ParamIn.bActionType.Equals(ActionType.INSERT)) {
                    AlterationOfShareResult.wStatus = 'A';
                }
                List<SetAlterationOfShareResult> list = new List<SetAlterationOfShareResult>();
                list.Add(
                     new SetAlterationOfShareResult {
                         RowID = AlterationOfShareResult.RowID,
                         wUpdBy = (long)base.UpdateUserRid,
                         wCrtBy = (long)base.UpdateUserRid,
                         wDate = AlterationOfShareResult.wDate,
                         wAgentCodeIn = AlterationOfShareResult.wAgentCodeIn,
                         wReasonOfAlteration = string.IsNullOrWhiteSpace(AlterationOfShareResult.wReasonOfAlteration) ? string.Empty : AlterationOfShareResult.wReasonOfAlteration,
                         wActionCode = string.IsNullOrWhiteSpace(AlterationOfShareResult.wActionCode) ? string.Empty : AlterationOfShareResult.wActionCode,
                         wCurrCode = string.IsNullOrWhiteSpace(AlterationOfShareResult.wCurrCode) ? string.Empty : AlterationOfShareResult.wCurrCode,
                         wNumberOfSharesChanged = AlterationOfShareResult.wNumberOfSharesChanged,
                         wCurrentShares = AlterationOfShareResult.wCurrentShares,
                         wStatus = AlterationOfShareResult.wStatus,
                         wRegionCode = string.IsNullOrWhiteSpace(AlterationOfShareResult.wRegionCode) ? "-1" : AlterationOfShareResult.wRegionCode,
                         wHandler = AlterationOfShareResult.wHandler
                     });

                SetAlterationOfShareRt rt = new SetAlterationOfShareRt() { bIp = LoginInfo.wCurrentIp };

                rt.pLst = list.ToArray();
                rt.bActionType = ParamIn.bActionType.ToString().ToCharArray()[0];
                rt.bMainCompNo = LoginInfo.wCompMainNo;
                __repository.SetAlterationOfShare(rt, ParamIn.bActionType);
                Run_CloseCommand();
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1} - {2}", Lang.typeALTERATIONOFSHARE_Core, ParamIn.bActionType.ToString(), ex.Message));
            } finally {
                IsBusy = false;
            }
            base.Run_SaveCommand();
        }

        #endregion
        #region CloseCommand
        public override bool Before_CloseCommand() {
            if (!IsDirty) {
                IsDirty = CompareAlterationOfShareDtl();
            }
            return base.Before_CloseCommand();
        }
        #endregion

        #region Private Methods
        private bool CompareAlterationOfShareDtl() {
            if (AlterationOfShareResult.wActionCode != _oldAlterationOfShareResult.wActionCode)
                return true;
            else if (UcAgentVM.wAgentCodeIn != _oldAlterationOfShareResult.wAgentCodeIn)
                return true;
            else if (AlterationOfShareResult.wCurrCode != _oldAlterationOfShareResult.wCurrCode)
                return true;
            else if (AlterationOfShareResult.wCurrentShares != _oldAlterationOfShareResult.wCurrentShares)
                return true;
            else if (AlterationOfShareResult.wDate != _oldAlterationOfShareResult.wDate)
                return true;
            else if (AlterationOfShareResult.wHandler != _oldAlterationOfShareResult.wHandler)
                return true;
            else if (AlterationOfShareResult.wNumberOfSharesChanged != _oldAlterationOfShareResult.wNumberOfSharesChanged)
                return true;
            else if (AlterationOfShareResult.wReasonOfAlteration != _oldAlterationOfShareResult.wReasonOfAlteration)
                return true;
            else if (AlterationOfShareResult.wRegionCode != _oldAlterationOfShareResult.wRegionCode)
                return true;
            else if (AlterationOfShareResult.wStatus != _oldAlterationOfShareResult.wStatus)
                return true;

            return false;
        }
        private bool ValidateAlterationOfShare() {
            if ((AlterationOfShareResult.wDate == null || AlterationOfShareResult.wDate == DateTime.MinValue)) {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAlterationOfShare, " " + Lang.wDate)));
                return false;
            } else if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn) || UcAgentVM.wAgentCodeIn.Trim() == "") {
                ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wAlterationOfShare, " " + Lang.wAgentCodeIn)));
                return false;
            }
            return true;
        }

        private void LoadDropDown() {
            RegionLst = Utils.LoadLookupData("REGION");
            CurrencyLst = Utils.LoadLookupData("CURRENCY");
            ActionLst = Utils.LoadLookupData("CHANGE_SHARE_ACTION");

            StatusLst = new ObservableCollection<Option>();
            foreach (Option result in CRMStatusOptionLst.Options)
                StatusLst.Add(new Option { Title = result.Title, Key = result.Key.ToString() });
        }

        private void LoadUserList() {
            IsBusy = true;
            List<GetUsers_ByDept_AgentResult> _userLst = new List<GetUsers_ByDept_AgentResult>();
            UsrLst = new ObservableCollection<Option>();
            try {
                GetUsers_ByDeptRt _rt = new GetUsers_ByDeptRt() {
                    pDept = string.Empty,
                    pStatus = string.Empty,
                    bLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                GetUsers_ByDeptRp _u = __repository.GetUsers_ByDept_Agent(_rt);

                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {

                        _userLst = new List<GetUsers_ByDept_AgentResult>(_u.wLst);
                        foreach (var item in _userLst) {
                            UsrLst.Add(new Option { Title = item.wCName.ToString(), Key = item.RowID.ToString() });
                        }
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
}

