using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.AgentService;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel {
    public class CustomerDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CustomerDtlViewModel>(TypeKey);
        }

        private AgentRepository _repository = new AgentRepository();

        #region getters and setters
        private GetCustomer_ByRowIDResult _CustomerResult;
        public GetCustomer_ByRowIDResult CustomerResult {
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
        bool _IsAgentRove = false;

        //由于单纯赋值wAgentCodeIn给UcAgentVM会导致wAgentCodeIn最后变为空,所以暂时用临时变量
        private string _wAgentCodeIn = "";

        private UcPhotoViewModel _ucPhotoVM1;
        public UcPhotoViewModel UcPhotoVM1 {
            get {
                if (_ucPhotoVM1 == null) {
                    _ucPhotoVM1 = new UcPhotoViewModel(Lang.txtUploadID, FileCategory.CUSTOMER.ToString(), "mCustomer", null, FileType.ID.ToString(), true);
                    _ucPhotoVM1.borderThickness = 0;
                    _ucPhotoVM1.isVisReadOnly = Visibility.Visible;
                }
                return _ucPhotoVM1;
            }
        }

        private UcPhotoViewModel _ucPhotoVM2;
        public UcPhotoViewModel UcPhotoVM2 {
            get {
                if (_ucPhotoVM2 == null) {
                    _ucPhotoVM2 = new UcPhotoViewModel(Lang.txtUploadPassport, FileCategory.CUSTOMER.ToString(), "mCustomer", null, FileType.PASSPORT.ToString(), true);
                    _ucPhotoVM2.borderThickness = 0;
                    _ucPhotoVM2.isVisReadOnly = Visibility.Visible;
                }
                return _ucPhotoVM2;
            }
        }

        private UcPhotoViewModel _ucPhotoVM3;
        public UcPhotoViewModel UcPhotoVM3 {
            get {
                if (_ucPhotoVM3 == null) {
                    _ucPhotoVM3 = new UcPhotoViewModel(Lang.txtUploadPhoto, FileCategory.CUSTOMER.ToString(), "mCustomer", null, FileType.PHOTO.ToString(), true);
                    _ucPhotoVM3.borderThickness = 0;
                    _ucPhotoVM3.isVisReadOnly = Visibility.Visible;
                }
                return _ucPhotoVM3;
            }
        }

        private UcPhotoViewModel _ucPhotoVM4;
        public UcPhotoViewModel UcPhotoVM4 {
            get {
                if (_ucPhotoVM4 == null) {
                    _ucPhotoVM4 = new UcPhotoViewModel(Lang.txtUploadAppForm, FileCategory.CUSTOMER.ToString(), "mCustomer", null, FileType.APPLICATION.ToString(), true);
                    _ucPhotoVM4.borderThickness = 0;
                    _ucPhotoVM4.isVisReadOnly = Visibility.Visible;
                }
                return _ucPhotoVM4;
            }
        }

        private string _TitleName = Lang.typeROVECUSTOMERDTL_Core;
        public string TitleName {
            get { return _TitleName; }
            set {
                Set(() => TitleName, ref _TitleName, value);
            }
        }

        private DataList<GetCustomerMemberClubResult> _CustomerMemberClubMapping;
        public DataList<GetCustomerMemberClubResult> CustomerMemClubMapping {
            get { return _CustomerMemberClubMapping; }
            set {
                Set(() => CustomerMemClubMapping, ref _CustomerMemberClubMapping, value);
            }
        }

        private List<long> DelCustMemClubLst = new List<long>();
        private ObservableCollection<CustMemberClubMappingModel> _CustomerMemberClubMapping_Display;
        public ObservableCollection<CustMemberClubMappingModel> CustomerMemberClubMapping_Display {
            get { return _CustomerMemberClubMapping_Display; }
            set { Set(() => CustomerMemberClubMapping_Display, ref _CustomerMemberClubMapping_Display, value); }
        }

        public ICommand _DelCustMemClub;
        public ICommand DelCustMemClub {
            get {
                if (_DelCustMemClub == null)
                    _DelCustMemClub = new RelayCommand<CustMemberClubMappingModel>((param) => this.OnDelCustMemClub(param));
                return _DelCustMemClub;
            }
        }

        public ICommand _AddCustMemClub;
        public ICommand AddCustMemClub {
            get {
                if (_AddCustMemClub == null) {
                    _AddCustMemClub = new RelayCommand(
                       () => this.OnAddCustMemClub(),
                      () => true);
                }
                return _AddCustMemClub;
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

            if (CustomerResult.wIsCertification == 'Y' && (string.IsNullOrEmpty(CustomerResult.wIDNo) || string.IsNullOrEmpty(CustomerResult.wIDType))) {
                ShowMessage(DialogType.Error, Lang.msgIsCertification);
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
            FunctionCd = ViewModelCode.CUSTOMERDTL;
            ModuleTitle = "Customer Dtl";
            //SetDtlTitleName(Lang.txtCustomerDtl);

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
                    CustomerResult = new GetCustomer_ByRowIDResult() { RowID = -1, wIsTelbet = 'N', wGroup = "ROVE", wStatus = 'A' };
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
            _IsAgentRove = PageActionType.HasFlag(ActionType.EDIT);

            CustomerMemClubMapping = new DataList<GetCustomerMemberClubResult>();
            CustomerMemberClubMapping_Display = new ObservableCollection<CustMemberClubMappingModel>();

            base.Preload();
        }
        public override void Run_CloseCommand() {
            base.Run_CloseCommand();
        }
        #endregion

        #region private Function
        private async void LoadData() {
            GetCustomer_ByRowIDRp _c = await _repository.GetCustomer_ByRowId((ParamIn == null) ? -1 : ((EditCustomerMessage)ParamIn).RowId);
            CustomerResult = _c.wLst;
            if (CustomerResult != null) {
                UcAgentCdVM.wAgentCodeIn = CustomerResult.wAgentCodeIn;
                _wAgentCodeIn = CustomerResult.wAgentCodeIn;

                UcPhotoVM1.wRefRID = CustomerResult.RowID;
                UcPhotoVM2.wRefRID = CustomerResult.RowID;
                UcPhotoVM3.wRefRID = CustomerResult.RowID;
                UcPhotoVM4.wRefRID = CustomerResult.RowID;
                LoadCustomerMemberClub();
            }
            UcAgentCdVM.GetAgentCommand.Execute(null);
        }

        public async void LoadCustomerMemberClub() {
            GetCustomerMemberClubRp _rp = await _repository.GetCustomerMemberClub(new GetCustomerMemberClubRt() {
                wCustomerRID = CustomerResult.RowID
            });
            if (_rp.msg == "OK") {
                CustomerMemClubMapping = new DataList<GetCustomerMemberClubResult>(_rp.wLst);

                CustomerMemberClubMapping_Display = new ObservableCollection<CustMemberClubMappingModel>();
                foreach (var item in CustomerMemClubMapping) {
                    var _DisplayData = CustomerMemberClubMapping_Display.Where(q => q.RowID == item.RowID);
                    if (!_DisplayData.Any()) {
                        CustomerMemberClubMapping_Display.Add(new CustMemberClubMappingModel() {
                            wCustomerRID = item.wCustomerRID,
                            wAgentCodeIn = item.wAgentCodeIn,
                            wMemberClubID = item.wMemberClubID,
                            wMemberClubRID = item.wMemberClubRID,
                            wCName = item.wCName,
                            wUpdDt = item.wUpdDt,
                            RowID = item.RowID
                        });
                    }
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }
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
            GetChkDuplicateCustomerRt _rt = new GetChkDuplicateCustomerRt();
            _rt.pAgentCodeIn = UcAgentCdVM.wAgentCodeIn;
            _rt.pCustCName = CustomerResult.wCustCName;
            _rt.pStatus = "A";
            _rt.pTelbCustomerID = CustomerResult.wTelbCustomerID;
            GetChkDuplicateCustomerRp _c = await _repository.GetChkDuplicateCustomer(_rt);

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


            if (_chkAct != true) {
                ChkUsingCustomerName();
            } else {
                if (_c != null && _c.wRecordCount == 0) {
                    _chkCanAct = true;
                } else {
                    _chkCanAct = false;
                }
                RealSaveData();
            }
        }

        private bool ChkMembershipClub() {
            bool result = true;
            var groupMemClub = from m in CustomerMemberClubMapping_Display
                               group m by new { m.wMemberClubRID, m.wMemberClubID } into g
                               where g.Skip(1).Any()
                               from m in g
                               select m;
            if (CustomerMemberClubMapping_Display.Where(c => c.wMemberClubRID == 0).Any()) {
                ShowMessage(DialogType.Error, Lang.txtMsgInfoPlsSelect_MembershipClub);
                result = false;

            } else if (CustomerMemberClubMapping_Display.Where(c => string.IsNullOrEmpty(c.wMemberClubID)).Any()) {
                ShowMessage(DialogType.Error, Lang.txtMsgInfoPlsInput_MemberID);
                result = false;
            } else if (groupMemClub.Count() > 0) {
                ShowMessage(DialogType.Error, Lang.txtMsgInfoDuplicate_MembershipClub);
                result = false;
            }
            return result;
        }

        private async void ChkUsingCustomerName() {
            GetCheckAllCustomerRt _rt = new GetCheckAllCustomerRt();
            _rt.pAgentCodeIn = CustomerResult.wAgentCodeIn;
            _rt.pCustCName = CustomerResult.wCustCName;
            GetCheckAllCustomerRp _c = await _repository.GetCheckAllCustomer(_rt);
            if (_c.msg == "OK") {
                if (_c != null && _c.wRecordCount > 0 && _chkNotDouble == true) {
                    _chkStatus = true;
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
            }
            RealSaveData();
        }

        private async void RealSaveData() {
            if (!ChkMembershipClub()) {
                return;
            }
            if (_IsAgentRove == false) {//不是巨額用戶不能添加巨額客戶
                GetAgentRoveCntByAgentCodeInRt _rt = new GetAgentRoveCntByAgentCodeInRt();
                _rt.pAgentCodeIn = CustomerResult.wAgentCodeIn;
                GetAgentRoveCntByAgentCodeInRp _c = await _repository.GetAgentRoveCntByAgentCodeIn(_rt);
                if (_c.msg == "OK") {
                    if (_c != null && _c.pCount > 0) {
                        _IsAgentRove = true;
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }
            }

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

            if (_IsAgentRove == false) {
                ShowMessage(DialogType.Information, Lang.global_msgInfoIsNotAgentRove);
                return;
            }

            CustomerResult.wUpdBy = base.UpdateUserRid ?? 0;
            CustomerResult.wCageCodeIn = LoginInfo.wCageCodeIn;
            CustomerResult.wAgentCodeIn = UcAgentCdVM.wAgentCodeIn != null ? UcAgentCdVM.wAgentCodeIn : _wAgentCodeIn;
            CustomerResult.wCompNo = LoginInfo.wCompNo;
            //CustomerResult.wType = FunctionCd == ViewModelCode.ROVECUSTOMERDTL && ParamIn.bActionType == ActionType.INSERT ? "ROVE" : CustomerResult.wType;
            List<GetCustomer_ByRowIDResult> CustomerList = new List<GetCustomer_ByRowIDResult>();
            CustomerList.Add(CustomerResult);
            SetBaseRp _rtn = await _repository.SetCustomer(new SetCustomerRt() { pCustomerData = CustomerList.ToArray(), bActionType = ParamIn.bActionType == ActionType.EDIT ? 'U' : 'I' });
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
                    SetCustomerMemberClubRt _rt = new SetCustomerMemberClubRt();
                    List<GetCustomerMemberClubResult> tmpData = new List<GetCustomerMemberClubResult>();
                    foreach (CustMemberClubMappingModel model in CustomerMemberClubMapping_Display) {
                        if (model.RowID == null || model.RowID == 0) {
                            tmpData.Add(new GetCustomerMemberClubResult() {
                                RowID = 0, wAgentCodeIn = _wAgentCodeIn, wUpdBy = base.UpdateUserRid ?? 0, wCustomerRID = model.wCustomerRID, wMemberClubID = model.wMemberClubID,
                                wMemberClubRID = model.wMemberClubRID, RecordState = "I"
                            });
                        } else {
                            tmpData.Add(new GetCustomerMemberClubResult() {
                                RowID = model.RowID, wAgentCodeIn = _wAgentCodeIn, wUpdBy = base.UpdateUserRid ?? 0, wCustomerRID = model.wCustomerRID, wMemberClubID = model.wMemberClubID,
                                wMemberClubRID = model.wMemberClubRID, RecordState = "U"
                            });
                        }
                    }
                    foreach (long id in DelCustMemClubLst) {
                        tmpData.Add(new GetCustomerMemberClubResult() { RowID = id, RecordState = "D" });
                    }
                    _rt.pData = tmpData.ToArray();
                    _rt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn.msg = await _repository.SetCustomerMemberClub(_rt);
                    base.Run_CloseCommand();
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
            }
        }

        private void OnDelCustMemClub(CustMemberClubMappingModel item) {
            CustomerMemberClubMapping_Display.Remove(item);
            if (item.RowID != null)
                DelCustMemClubLst.Add(item.RowID);
        }

        private void OnAddCustMemClub() {
            CustomerMemberClubMapping_Display.Add(new CustMemberClubMappingModel() { wCustomerRID = CustomerResult.RowID, wAgentCodeIn = _wAgentCodeIn, wUpdDt = System.DateTime.Now });
        }
        #endregion
    }
}
