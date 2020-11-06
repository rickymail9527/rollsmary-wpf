using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel {
    /// <summary>
    /// 巨額用戶記錄
    /// </summary>
    public class CustBlackListDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CustBlackListDtlViewModel>(TypeKey);
        }

        #region private properties
        private IAgentRepository _repository;
        #endregion

        #region Constructor
        public CustBlackListDtlViewModel(IAgentRepository repository) {
            _repository = repository;
            ChkCompBlackLstSettingCommand = new RelayCommand<bool>(ChkCompBlackLstSetting);
        }
        #endregion

        #region ICommand
        public ICommand ChkCompBlackLstSettingCommand { get; set; }
        #endregion


        #region getters and setters
        private GetCustBlackList_ByRowIDResult _CustBlackListResult;
        public GetCustBlackList_ByRowIDResult CustBlackListResult {
            get { return _CustBlackListResult; }
            set { Set(() => CustBlackListResult, ref _CustBlackListResult, value); }
        }

        private bool _IsEnable = false;
        public bool IsEnable {
            get { return _IsEnable; }
            set {
                Set(() => IsEnable, ref _IsEnable, value);

                if (UcAgentCdVM != null) {
                    UcAgentCdVM.wIsEnabled = IsEnable;
                }
                if (UcCompanyVM != null) {
                    UcCompanyVM.wIsEnabled = IsEnable;
                }

            }
        }

        private UcAgentViewModel __ucAgentCdVM;
        public UcAgentViewModel UcAgentCdVM {
            get { return __ucAgentCdVM; }
            set { Set(() => UcAgentCdVM, ref __ucAgentCdVM, value); }
        }

        private RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel _UcCompanyVM;
        public RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel UcCompanyVM {
            get {
                //Load when using control
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel();
                    _UcCompanyVM.IsShowAllLocation = UcCompanyVM.IsShowComp = _UcCompanyVM.IsShowCurrCode = _UcCompanyVM.IsShowAllCompany = _UcCompanyVM.IsShowLocation = false;
                    _UcCompanyVM.IsShowDropDownComp = true;
                }
                return _UcCompanyVM;
            }
        }

        //2019-08-23 黑名單類型為賭場黑名單時顯示多選不同賭場
        private List<Option> _CompBlackLst = Share.Global.OptionLst.CompBlackOptionLst.Options;
        public List<Option> CompBlackLst {
            get { return _CompBlackLst; }
            set {

                Set(() => CompBlackLst, ref _CompBlackLst, value);
            }
        }

        private ICommand _selectAllCommand;
        public ICommand SelectAllCommand {
            get {
                if (_selectAllCommand == null) {
                    _selectAllCommand = new RelayCommand(OnSelectAllCommand);
                }
                return _selectAllCommand;
            }
        }

        private ICommand _unSelectAllCommand;
        public ICommand UnSelectAllCommand {
            get {
                if (_unSelectAllCommand == null) {
                    _unSelectAllCommand = new RelayCommand(OnUnSelectAllCommand);
                }
                return _unSelectAllCommand;
            }
        }

        private void OnSelectAllCommand() {
            if (CompBlackLst != null) {
                foreach (var _item in CompBlackLst) {
                    _item.IsSelected = true;
                }
            }

        }
        private void OnUnSelectAllCommand() {
            if (CompBlackLst != null) {
                foreach (var _item in CompBlackLst) {
                    _item.IsSelected = false;
                }
            }

        }
        //2019-08-24 賭場黑名單 多選不同賭場可見性
        private Visibility _VisCompBlackLst;
        public Visibility VisCompBlackLst { get { return _VisCompBlackLst; } set { Set(() => VisCompBlackLst, ref _VisCompBlackLst, value); } }
        private bool _wIsChecked;
        public bool wIsChecked { get { return _wIsChecked; } set { Set(() => wIsChecked, ref _wIsChecked, value); } }
        #endregion

        #region public Function

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.CUSTBLACKLISTDTL;
            ModuleTitle = Lang.txtCustBlackListDtl;
            SetDtlTitleName(Lang.txtCustBlackListDtl);
            base.Set_ViewModel();
        }

        public override void Preload() {

            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            //if (string.IsNullOrEmpty(UcAgentCdVM.wAgentCode)) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgMissData);
            //    return false;
            //}
            CustBlackListResult.wCompBlackList = "";
            if (CustBlackListResult.wIsCompBlackList == "Y") {
                foreach (Option CompBlackListOpt in CompBlackLst) {
                    if (CompBlackListOpt.IsSelected) {
                        CustBlackListResult.wCompBlackList = CustBlackListResult.wCompBlackList + CompBlackListOpt.Key + ",";
                    }
                }
            }
            if (String.IsNullOrEmpty(CustBlackListResult.wCustCName) || String.IsNullOrEmpty(CustBlackListResult.wCustEName) || String.IsNullOrEmpty(CustBlackListResult.wIDNo) || (CustBlackListResult.wIsDICJBlackList == "N" && CustBlackListResult.wIsCompBlackList == "N" && CustBlackListResult.wIsGroupBlackList == "N") || (CustBlackListResult.wIsCompBlackList == "Y" && CustBlackListResult.wCompBlackList == "")) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_DelCommand() {
            //if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.msgAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
            SaveData('D');
            base.Run_DelCommand();
            //}
        }

        #endregion

        #region private Function        

        private async void LoadData() {
            foreach (var i in CompBlackLst) {
                i.IsSelected = false;
            }
            wIsChecked = false;
            ChkCompBlackLstSetting(wIsChecked);
            UcCompanyVM.wCompNo = LoginInfo.wCompNo;
            GetCustBlackList_ByRowIDRp _c = await _repository.GetCustBlackList_ByRowId((ParamIn == null) ? -1 : ((EditAgentMessage)ParamIn).RowId);
            CustBlackListResult = _c.wLst;
            if (CustBlackListResult != null) {
                if (CustBlackListResult.wIsCompBlackList == "Y") {
                    wIsChecked = true;
                    ChkCompBlackLstSetting(wIsChecked);
                    if (!string.IsNullOrEmpty(CustBlackListResult.wCompBlackList)) {
                        foreach (string _to in CustBlackListResult.wCompBlackList.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries)) {
                            if (_to != "")
                                foreach (var i in CompBlackLst) {
                                    if (i.Key == _to) {
                                        i.IsSelected = true;
                                        break;
                                    }
                                }
                        }
                    }
                }
                IsEnable = false;

            } else {
                IsEnable = true;
                CustBlackListResult = new GetCustBlackList_ByRowIDResult() {
                    wCompNo = LoginInfo.wCompNo,
                    wCustCName = "",
                    wCustEName = "",
                    wBirthDate = DateTime.Now.Date,
                    wStatus = 'A',
                    wSex = 'M',
                    wIDType = "ID",
                    wIDNo = "",
                    wIsDICJBlackList = "N",
                    wIsCompBlackList = "N",
                    wIsGroupBlackList = "N",
                    wCompBlackList = "",
                    wRemark = ""
                };
                Set_CommandEnable(CommandLst.DelCommand, false);
            }
        }

        private async void SaveData(char? bActionType = null) {
            CustBlackListResult.wCompNo = UcCompanyVM.wCompNo;
            CustBlackListResult.wUpdBy = (base.UpdateUserRid ?? 0);
            CustBlackListResult.wUpdDt = DateTime.UtcNow.AddHours(8);
            CustBlackListResult.wCurDateTime = DateTime.UtcNow.AddHours(8);
            CustBlackListResult.wBirthDate = CustBlackListResult.wBirthDate.Date;
            if ((CustBlackListResult.wStatus != 'T' && CustBlackListResult.wStatus != 'I') || string.IsNullOrEmpty(CustBlackListResult.wStatus.ToString())) {
                CustBlackListResult.wStatus = 'A';
            }
            SetBaseRp _rtn = await _repository.SetCustBlackList(new List<GetCustBlackList_ByRowIDResult>() { CustBlackListResult }, bActionType == null ? ((EditAgentMessage)ParamIn).pActionType : bActionType.Value);
            if (_rtn.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }

        private void ChkCompBlackLstSetting(bool flag) {
            VisCompBlackLst = Visibility.Collapsed;
            if (flag) {
                VisCompBlackLst = Visibility.Visible;
            }
        }
        #endregion

    }
}
