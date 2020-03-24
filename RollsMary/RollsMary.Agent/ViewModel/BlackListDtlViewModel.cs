using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Windows;

namespace RollsMary.Agent.ViewModel {
    /// <summary>
    /// 巨額用戶記錄
    /// </summary>
    public class BlackListDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {

            base.Cleanup();
            if (UcPhotooSUNERVM1 != null) {
                UcPhotooSUNERVM1.ClearPhoto();
            }
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<BlackListDtlViewModel>(TypeKey);
        }

        #region private properties
        private IAgentRepository _repository;
        #endregion

        #region Constructor
        public BlackListDtlViewModel(IAgentRepository repository) {
            _repository = repository;
            // ChkCompNoBlackLstSettingCommand = new RelayCommand<bool>(ChkCompNoBlackLstSetting);
        }
        #endregion

        //#region ICommand
        //public ICommand ChkCompNoBlackLstSettingCommand { get; set; }
        //#endregion


        #region getters and setters

        private RelayCommand _DateNeverCommand = null;

        public RelayCommand DateNeverCommand {
            get {
                if (_DateNeverCommand == null) {
                    _DateNeverCommand = new RelayCommand(
                       () => this.OnDateNeverCommand(),
                      () => true);
                }
                return _DateNeverCommand;
            }
        }

        private GetBlackList_ByRowIDResult _BlackListResult;
        public GetBlackList_ByRowIDResult BlackListResult {
            get { return _BlackListResult; }
            set { Set(() => BlackListResult, ref _BlackListResult, value); }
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
        //2019-09-02 黑名單類型為賭場黑名單時場館可見性

        private string _IsCompBlackList;
        public string IsCompBlackList {
            get {
                return _IsCompBlackList;
            }
            set {
                Set(() => IsCompBlackList, ref _IsCompBlackList, value);
                RaisePropertyChanged("VisCompNoBlackLst");
            }
        }
        public bool VisCompNoBlackLst {
            get { return IsCompBlackList == "COMP"; }
        }


        private UcPhotoSUNERPViewModel _ucPhotooSUNERVM1;
        public UcPhotoSUNERPViewModel UcPhotooSUNERVM1 {
            get {
                if (_ucPhotooSUNERVM1 == null) {
                    _ucPhotooSUNERVM1 = new UcPhotoSUNERPViewModel(Lang.txtUploadPhoto, "", "BlackList", null, FileType.PHOTO.ToString(), true);
                    _ucPhotooSUNERVM1.borderThickness = 0;
                    _ucPhotooSUNERVM1.isVisReadOnly = Visibility.Visible;
                }
                return _ucPhotooSUNERVM1;
            }
        }

        #endregion

        #region public Function

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.BLACKLISTDTL;
            ModuleTitle = Lang.txtBlackListDtl;
            SetDtlTitleName(Lang.txtBlackListDtl);
            base.Set_ViewModel();
        }

        public override void Preload() {

            LoadData();
            base.Preload();
        }


        private void OnDateNeverCommand() {
            BlackListResult.ProhibitEndDate = null;
        }

        public override bool Before_SaveCommand() {
            BlackListResult.BlackListType = IsCompBlackList;
            if (IsCompBlackList != "COMP") {
                BlackListResult.BlackListCompNo = 0;
            }
            if ((String.IsNullOrEmpty(BlackListResult.BlackListName) && String.IsNullOrEmpty(BlackListResult.BlackListTransliterate) && String.IsNullOrEmpty(BlackListResult.IDNo))) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoBlackListNameOrTransliterateOrIDNo);
                return false;
            } else if (String.IsNullOrEmpty(BlackListResult.BlackListType)) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoBlackListType);
                return false;
            } else if (BlackListResult.BlackListType == "COMP" && BlackListResult.BlackListCompNo == 0) {
                ShowMessage(DialogType.Caution, Lang.global_msgInfoBlackListCompNo);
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
            IsCompBlackList = "";
            UcCompanyVM.wCompNo = LoginInfo.wCompNo;
            GetBlackList_ByRowIDRp _c = await _repository.GetBlackList_ByRowID((ParamIn == null) ? -1 : ((EditAgentMessage)ParamIn).RowId);
            BlackListResult = _c.wLst;
            if (BlackListResult != null) {
                IsCompBlackList = BlackListResult.BlackListType;
                if (IsCompBlackList != "COMP") {
                    BlackListResult.BlackListCompNo = 0;
                }
                UcPhotooSUNERVM1.wRefRID = BlackListResult.RowID;
                IsEnable = false;

            } else {
                IsEnable = true;
                BlackListResult = new GetBlackList_ByRowIDResult() {
                    BlackListName = "",
                    BlackListTransliterate = "",
                    Nationality = "",
                    BirthDate = null,
                    RecStatus = 'A',
                    IDTypeName = "",
                    IDNo = "",
                    BlackListType = "",
                    BlackListCompNo = 0,
                    ProhibitEndDate = null,
                    Remark = ""
                };
                Set_CommandEnable(CommandLst.DelCommand, false);
            }
        }

        private async void SaveData(char? bActionType = null) {
            BlackListResult.UpdBy = (base.UpdateUserRid ?? 0);
            BlackListResult.UpdDT = DateTime.UtcNow.AddHours(8);
            BlackListResult.CrtTimestamp = DateTime.UtcNow.AddHours(8);
            BlackListResult.BirthDate = BlackListResult.BirthDate;
            BlackListResult.ProhibitEndDate = (BlackListResult.ProhibitEndDate != null) ? BlackListResult.ProhibitEndDate : Convert.ToDateTime(ConstantString.STR_VALID_DATE_PERMANENT);
            if ((BlackListResult.RecStatus != 'T' && BlackListResult.RecStatus != 'I') || string.IsNullOrEmpty(BlackListResult.RecStatus.ToString())) {
                BlackListResult.RecStatus = 'A';
            }
            SetBaseRp _rtn = await _repository.SetBlackList(new List<GetBlackList_ByRowIDResult>() { BlackListResult }, bActionType == null ? ((EditAgentMessage)ParamIn).pActionType : bActionType.Value);
            if (_rtn.msg == "OK") {
                // Add Photo
                var _result = true;
                if (UcPhotooSUNERVM1.NewPhoto == true) {
                    _result &= UcPhotooSUNERVM1.SaveFile(_rtn.ReturnRowID.ToString(), base.UpdateUserRid);
                }
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }

        #endregion

    }
}
