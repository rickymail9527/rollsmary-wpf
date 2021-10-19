using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Service;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel {
    public sealed class AgentAccountLockLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            if (_UcPagerVM != null) {
                _UcPagerVM.PropertyChanged -= _UcPagerVM_PropertyChanged;
                _UcPagerVM.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<AgentAccountLockLstViewModel>(TypeKey);
        }

        private string unlockType;
        private IAgentRepository __repository;

        private AgentRepository _repository = new AgentRepository();
        public AgentAccountLockLstViewModel() {


        }


        #region "getters and setters"

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.PageSize = 20;
                    _UcPagerVM.PageNum = 1;
                    _UcPagerVM.PropertyChanged += _UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        private ObservableCollection<GetFinanceAppsAgentTelLockResult> _GetGetFinanceAppsAgentTelLockList;
        public ObservableCollection<GetFinanceAppsAgentTelLockResult> GetFinanceAppsAgentTelLockList {
            get {
                return _GetGetFinanceAppsAgentTelLockList;
            }
            set {
                Set(() => GetFinanceAppsAgentTelLockList, ref _GetGetFinanceAppsAgentTelLockList, value);
            }
        }

        public List<Share.Models.CountryCodeModel> CountryData { get { return SysInfo.CountryCode; } }
        private bool _isShowTel = true;//OP#41838, true: not using tel mask now
        public bool IsShowTel {
            get { return _isShowTel; }
            set {
                Set(() => IsShowTel, ref _isShowTel, value);
            }
        }
        public ICommand __showTelCommand;
        public ICommand ShowTelCommand {
            get {
                if (__showTelCommand == null) {
                    __showTelCommand = new RelayCommand(() => this.OnShowTelCommand(), () => true);
                }

                return __showTelCommand;
            }
        }
        #endregion


        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.AGENTACCOUNTLOCK;
            base.Set_ViewModel();
        }


        public override void Preload() {
            Run_Base_Command(CommandLst.SearchCommand);
            base.Preload();

        }

        public override void Run_SearchCommand() {
            LoadData();
            base.Run_SearchCommand();
        }

        private RelayCommand<object> __unlockCommand = null;

        public RelayCommand<object> UnlockCommand {
            get {
                if (__unlockCommand == null) {
                    __unlockCommand = new RelayCommand<object>((param) => this.OnUnlockCommand(param));
                }
                return __unlockCommand;
            }
        }

        private void OnUnlockCommand(object item) {
            switch (unlockType) {
                case "UNLOCK_ACCOUNT":
                case "UNLOCK_IVR":
                    //OP#41838,App登入解鎖及IVR解鎖
                    Check_ActionCodeProcess(ActionType.UPDATE.ToString(), new ModelBase() {
                        bActionType = ActionType.UPDATE,
                        bData = item,
                    }, unlockType);
                    break;

                default:
                    Check_ActionCodeProcess(ActionType.UPDATE.ToString(), new ModelBase() {
                        bActionType = ActionType.UPDATE,
                        bData = item,
                    }, ViewModelCode.AGENT_SUMMARY);
                    break;
            }
        }

        private void OnShowTelCommand() {
            SearchStr = TitleName + " - 電話號碼";
            PopupAuthorized(null);//clear the pervious action code
            Check_ActionCodeProcess("SEARCH_SECRET", new ModelBase() {
            }, unlockType);
            SearchStr = "";
        }

        private async void LoadData() {
            try {
                IsBusy = true;

                if (ParamIn?.bType == "ACCOUNT_LOCK") {
                    TitleName = Lang.btnAppLoginUnlock;
                    unlockType = "UNLOCK_ACCOUNT";
                } else if (ParamIn?.bType == "IVR_LOCK") {
                    TitleName = Lang.btnIVRUnlock;
                    unlockType = "UNLOCK_IVR";
                } else {
                    TitleName = Lang.action_REQUESTUNLOCK_type;
                }

                GetFinanceAppsAgentTelLockRt _rt = new GetFinanceAppsAgentTelLockRt();
                _rt.pAgentCodeIn = ParamIn != null ? ParamIn.bAgentCodeIn : "0";
                _rt.pType = ParamIn != null ? ParamIn.bType : "";
                _rt.pPageSize = _UcPagerVM?.PageSize != null ? _UcPagerVM.PageSize : 20;
                _rt.pPageNum = _UcPagerVM?.PageNum != null ? _UcPagerVM.PageNum : 1;

                GetFinanceAppsAgentTelLockRp _rp = _repository.GetFinanceAppsAgentTelLock(_rt);
                if (_rp.msg == "OK") {

                    //var _rpLst = _rp?.wLst?.Where(s => s.ProcessID == ParamIn?.bType).ToList();

                    if (_rp != null && _rp.wLst != null && _rp.wLst.Count() > 0) {
                        GetFinanceAppsAgentTelLockList = new ObservableCollection<GetFinanceAppsAgentTelLockResult>(_rp.wLst);
                        UcPagerVM.RecordCount = _rp.wLst.Select(p => p.wRecordCount).FirstOrDefault() ?? 0;
                        //UcPagerVM.RecordCount = _rp.wLst.Count();
                    } else {
                        if (GetFinanceAppsAgentTelLockList != null) {
                            GetFinanceAppsAgentTelLockList.Clear();
                        }
                        UcPagerVM.RecordCount = 0;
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

        private void _UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    LoadData();
                    break;
            }
        }


        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            if (pParam != null) {
                if (pActionType == "UPDATE") {
                    GetFinanceAppsAgentTelLockResult item = (GetFinanceAppsAgentTelLockResult)pParam?.bData;

                    CreatePopup(typeof(RollsMary.Base.View.Popup.PopupIVRView), "CheckIVR", new RollsMary.Base.Model.ActionByModel() {
                        IVRType = IVRType.CHECKING_PWD,
                        pAgentCodeIn = item.AgentCodeIn,
                        pUpLvlAgentCodeIn = item.wUpLvlAgentCodeIn,
                        pType = item.wType
                    });

                    if (SysInfo.IVR != null) {
                        if (SysInfo.IVR.wExpireDateTime > System.DateTime.UtcNow.AddHours(8) && SysInfo.IVR.wAgentCodeIn == item.AgentCodeIn) {
                            //IVR Checking - Pass
                            SetUnlockFinanceAppAgentTelRt _pRt = new SetUnlockFinanceAppAgentTelRt();
                            _pRt.pAgentCodeIn = item.AgentCodeIn;
                            _pRt.pDialCode = item.DialCode;
                            _pRt.pLockType = item.ProcessID;
                            _pRt.pTel = item.Tel;
                            _pRt.pAppType = item.AppType;
                            _pRt.pUpdBy = base.UpdateUserRid ?? 1000000000;

                            SetUnlockFinanceAppAgentTelRp _rp = _repository.SetUnlockFinanceAppAgentTel(_pRt);
                            if (_rp.msg != "OK") {
                                ShowMessage(DialogType.Error, Lang.global_msgError + "/n" + _rp.msg);
                            }
                        }
                    }
                    LoadData();
                }
                if (pActionType == "SEARCH_SECRET") {
                    IsShowTel = true;
                }
            }
        }




    }

}
