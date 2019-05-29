using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Operate.Model;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Operate.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;
using System.Windows;

namespace RollsMary.Operate.ViewModel {
    /// <summary>
    ///  營運客人管理
    /// </summary>
    public class OperateCustomerDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<OperateCustomerDtlViewModel>(TypeKey);
        }

        #region private properties

        private IOperateDbRepository __repository;
        #endregion private properties

        public OperateCustomerDtlViewModel() {
            __repository = new OperateDbRepository();
        }

        #region getters and setters
        private GetCustomerFilterResult _CustomerResult;
        public GetCustomerFilterResult CustomerResult {
            get { return _CustomerResult; }
            set { Set(() => CustomerResult, ref _CustomerResult, value); }
        }
        private bool _IsEnable = false;
        //public bool IsEnable {
        //    get { return _IsEnable; }
        //    set { Set(() => IsEnable, ref _IsEnable, value); }
        //}
        private UcAgentViewModel __ucAgentCdVM;
        public UcAgentViewModel UcAgentCdVM {
            get {
                //Load when using control
                if (__ucAgentCdVM == null) {
                    __ucAgentCdVM = new UcAgentViewModel(this.FunctionCd);
                }
                return __ucAgentCdVM;
            }
        }
        bool __isCustomerPhoto = false;
        bool _chkChange = false;
        bool _chkChangeName = false;
        bool _chkStatus = false;
        bool _chkDuplicate = false;
        bool _chkNotDouble = false;
        bool _chkAct = false;
        bool _chkCanAct = false;
        bool _completePhoto = false;
        bool _completeCustomr = false;
        //bool _IsAgentRove = false;

        //由于单纯赋值wAgentCodeIn给UcAgentVM会导致wAgentCodeIn最后变为空,所以暂时用临时变量
        private string _wAgentCodeIn = "";

        private UcOpPhotoViewModel _ucPhotoVM1;
        public UcOpPhotoViewModel UcPhotoVM1 {
            get {
                if (_ucPhotoVM1 == null) {
                    _ucPhotoVM1 = new UcOpPhotoViewModel(Lang.txtUploadID, FileCategory.CUSTOMER.ToString(), "mCustomer", null, FileType.ID.ToString(), true);
                    _ucPhotoVM1.borderThickness = 0;
                    _ucPhotoVM1.isVisReadOnly = Visibility.Visible;
                }
                return _ucPhotoVM1;
            }
        }

        private UcOpPhotoViewModel _ucPhotoVM2;
        public UcOpPhotoViewModel UcPhotoVM2 {
            get {
                if (_ucPhotoVM2 == null) {
                    _ucPhotoVM2 = new UcOpPhotoViewModel(Lang.txtUploadPassport, FileCategory.CUSTOMER.ToString(), "mCustomer", null, FileType.PASSPORT.ToString(), true);
                    _ucPhotoVM2.borderThickness = 0;
                    _ucPhotoVM2.isVisReadOnly = Visibility.Visible;
                }
                return _ucPhotoVM2;
            }
        }

        private UcOpPhotoViewModel _ucPhotoVM3;
        public UcOpPhotoViewModel UcPhotoVM3 {
            get {
                if (_ucPhotoVM3 == null) {
                    _ucPhotoVM3 = new UcOpPhotoViewModel(Lang.txtUploadPhoto, FileCategory.CUSTOMER.ToString(), "mCustomer", null, FileType.PHOTO.ToString(), true);
                    _ucPhotoVM3.borderThickness = 0;
                    _ucPhotoVM3.isVisReadOnly = Visibility.Visible;
                }
                return _ucPhotoVM3;
            }
        }

        private UcOpPhotoViewModel _ucPhotoVM4;
        public UcOpPhotoViewModel UcPhotoVM4 {
            get {
                if (_ucPhotoVM4 == null) {
                    _ucPhotoVM4 = new UcOpPhotoViewModel(Lang.txtUploadAppForm, FileCategory.CUSTOMER.ToString(), "mCustomer", null, FileType.APPLICATION.ToString(), true);
                    _ucPhotoVM4.borderThickness = 0;
                    _ucPhotoVM4.isVisReadOnly = Visibility.Visible;
                }
                return _ucPhotoVM4;
            }
        }
        #endregion

        #region public function
        //Command Function
        public override bool Before_SaveCommand() {
            if (CustomerResult == null) return false;

            if (CustomerResult.wStatus == '\0') {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }
            return base.Before_SaveCommand();
        }
        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.OPERATECUSTOMERDTL;
            ModuleTitle = Lang.typeOPERATECUSTOMERDTL_Core;
            //SetDtlTitleName(Lang.txtCustomerDtl);
            SetDtlTitleName(Lang.typeOPERATECUSTOMERDTL_Core);

            base.Set_ViewModel();

        }
        public override void Preload() {

            //if (ParamIn.bFunctionCd == ViewModelCode.ROVECUSTOMERLST) {
            //    FunctionCd = ViewModelCode.ROVECUSTOMERDTL;
            //    SetDtlTitleName(Lang.txtCustomerDtl + "(" + Lang.global_txtCustomerGroup_ROVE + ")");

            //} else {
            //    FunctionCd = ViewModelCode.CUSTOMERDTL;
            //    SetDtlTitleName(Lang.txtCustomerDtl);
            //}


            switch (PageActionType) {
                case ActionType.INSERT:
                    CustomerResult = new GetCustomerFilterResult() { RowID = -1, wGroup = "ROVE", wStatus = 'A', wIsBlackList = 'N' };
                    break;
                case ActionType.EDIT:

                    LoadData();
                    break;
                default:
                    break;
            }

            if (UcAgentCdVM != null) {
                UcAgentCdVM.wIsEnabled = PageActionType.HasFlag(ActionType.INSERT);
            }
            //_IsAgentRove = PageActionType.HasFlag(ActionType.EDIT);
            base.Preload();
        }
        public override void Run_CloseCommand() {
            base.Run_CloseCommand();
        }
        #endregion

        #region private Function
        private async void LoadData() {
            GetCustomerFilterRt _rt = new GetCustomerFilterRt() { pCustRowID = (ParamIn == null) ? -1 : ((EditCustomerMessage)ParamIn).RowId };
            GetCustomerFilterRp _c = await __repository.GetCustomerFilterAsync(_rt);
            CustomerResult = _c.wLst.FirstOrDefault();
            if (CustomerResult != null) {
                UcAgentCdVM.wAgentCodeIn = CustomerResult.wAgentCodeIn;
                _wAgentCodeIn = CustomerResult.wAgentCodeIn;

                UcPhotoVM1.wRefRID = CustomerResult.RowID;
                UcPhotoVM2.wRefRID = CustomerResult.RowID;
                UcPhotoVM3.wRefRID = CustomerResult.RowID;
                UcPhotoVM4.wRefRID = CustomerResult.RowID;
            }
            UcAgentCdVM.GetAgentCommand.Execute(null);
        }

        private void SaveData() {
            _chkStatus = false;
            _chkDuplicate = false;
            _chkChange = false;
            _chkChangeName = false;
            _chkNotDouble = false;
            _chkAct = false;
            _completeCustomr = false;
            _completePhoto = false;
            _chkChange = true;

            if (CustomerResult.wStatus == 'T') {
                _chkChangeName = true;
            }

            if (_chkChangeName == true && CustomerResult.wCustCName != "") {
                ChkDuplicatOrDoubleName();
            }

            if (CustomerResult.wStatus == 'A') {
                _chkChangeName = true;
                _chkAct = true;
                ChkDuplicatOrDoubleName();
            } else {
                RealSaveData();
            }
        }

        //舊版本是分成兩個的，當時New的時候要Check是否重複，當時Edit的時候要Check是否Double
        private async void ChkDuplicatOrDoubleName() {
            GetCustomerFilterRt _rt = new GetCustomerFilterRt();
            _rt.pAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
            _rt.pCustCName = CustomerResult.wCustCName;
            _rt.pStatus = "A";
            GetCustomerFilterRp _c = await __repository.GetCustomerFilterAsync(_rt);

            switch (PageActionType) {
                case ActionType.INSERT:
                    if (_c != null && _c.wRecordCount > 0) {
                        _chkDuplicate = true;
                    }
                    break;
                case ActionType.EDIT:
                    if (_c != null && _c.wRecordCount <= 1) {
                        _chkNotDouble = true;
                    }
                    break;
            }


            //if (_chkAct != true) {
            //   // ChkUsingCustomerName();
            //} else 

            if (_chkAct == true) {
                if (_c != null && _c.wRecordCount == 0) {
                    _chkCanAct = true;
                } else {
                    _chkCanAct = false;
                }
                RealSaveData();
            }
        }

        //private async void ChkUsingCustomerName() {
        //    GetCheckAllCustomerRt _rt = new GetCheckAllCustomerRt();
        //    _rt.pAgentCodeIn = CustomerResult.wAgentCodeIn;
        //    _rt.pCustCName = CustomerResult.wCustCName;
        //    GetCheckAllCustomerRp _c = await __repository.GetCheckAllCustomer(_rt);
        //    if (_c.msg == "OK") {
        //        if (_c != null && _c.wRecordCount > 0 && _chkNotDouble == true) {
        //            _chkStatus = true;
        //        }
        //    } else {
        //        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
        //    }
        //    RealSaveData();
        //}

        private async void RealSaveData() {
            //if (_IsAgentRove == false) {//不是巨額用戶不能添加巨額客戶
            //    GetAgentRoveCntByAgentCodeInRt _rt = new GetAgentRoveCntByAgentCodeInRt();
            //    _rt.pAgentCodeIn = CustomerResult.wAgentCodeIn;
            //    GetAgentRoveCntByAgentCodeInRp _c = await __repository.GetAgentRoveCntByAgentCodeIn(_rt);
            //    if (_c.msg == "OK") {
            //        if (_c != null && _c.pCount > 0) {
            //            _IsAgentRove = true;
            //        }
            //    } else {
            //        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
            //    }
            //}

            if ((_chkStatus == true || _chkDuplicate == true && _chkChangeName == true)) {
                if (_chkStatus == true) {
                    ShowMessage(DialogType.Information, Lang.global_msgInfoTranUsed);
                    return;
                } else if (_chkDuplicate == true) {
                    ShowMessage(DialogType.Information, Lang.global_msgInfoCustomerUsed);
                    return;
                } else if (CustomerResult.wCustCName == "") {
                    ShowMessage(DialogType.Information, Lang.global_msgInfoPlsInputCustomerName);
                    return;
                } else {
                    //AcsUtils.SetHelpMsg(MessageType.Information, pMsg);
                }
            }

            //if (_IsAgentRove == false) {
            //    ShowMessage(DialogType.Information, Lang.global_msgInfoIsNotAgentRove);
            //    return;
            //}

            CustomerResult.wUpdBy = base.UpdateUserRid ?? 0;
            CustomerResult.wCageCodeIn = LoginInfo.wCageCodeIn;
            CustomerResult.wAgentCodeIn = UcAgentCdVM.wAgentCodeIn != null ? UcAgentCdVM.wAgentCodeIn : _wAgentCodeIn;
            CustomerResult.wCompNo = LoginInfo.wCompNo;
            //CustomerResult.wType = FunctionCd == ViewModelCode.ROVECUSTOMERDTL && ParamIn.bActionType == ActionType.INSERT ? "ROVE" : CustomerResult.wType;
            List<GetCustomerFilterResult> CustomerList = new List<GetCustomerFilterResult>();
            CustomerList.Add(CustomerResult);
            SetCustomerRp _rtn = await __repository.SetCustomerAsync(new SetCustomerRt() { pFilterLst = CustomerList.ToArray(), bActionType = ParamIn.bActionType == ActionType.EDIT ? 'U' : 'I' });
            if (_rtn.msg == "OK") {
                CustomerResult.RowID = _rtn.ReturnRowID;
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                // Add Photo
                var _result = true;
                if (UcPhotoVM1.NewPhoto == true) {
                    _result &= UcPhotoVM1.SaveFile(_rtn.ReturnRowID.ToString(), base.UpdateUserRid);
                }
                if (UcPhotoVM2.NewPhoto == true) {
                    _result &= UcPhotoVM2.SaveFile(_rtn.ReturnRowID.ToString(), base.UpdateUserRid);
                }
                if (UcPhotoVM3.NewPhoto == true) {
                    _result &= UcPhotoVM3.SaveFile(_rtn.ReturnRowID.ToString(), base.UpdateUserRid);
                }
                if (UcPhotoVM4.NewPhoto == true) {
                    _result &= UcPhotoVM4.SaveFile(_rtn.ReturnRowID.ToString(), base.UpdateUserRid);
                }

                if (_result) {
                    base.Run_CloseCommand();
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }

        #endregion
    }
}
