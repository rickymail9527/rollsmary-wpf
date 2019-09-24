using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;


namespace RollsMary.Marketing.ViewModel.Popup {

    public class PopUpMDAgentCompInfoViewModel : ViewModelBase {


        public override void Cleanup() {

            if (__UcNationCompVM != null) {

                __UcNationCompVM.Cleanup();
            }
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopUpMDAgentCompInfoViewModel>(TypeKey);
        }

        #region private properties

        private IMarketingRepository __repositoryDb;



        #endregion

        #region Constructor
        public PopUpMDAgentCompInfoViewModel(IMarketingRepository pRepository) {
            __repositoryDb = pRepository;
        }
        #endregion

        #region properties
        private List<Share.Models.Option> _EmployStatusLst = new List<Share.Models.Option>();
        public List<Share.Models.Option> EmployStatusLst {
            get {
                if (_EmployStatusLst.Count == 0)
                    _EmployStatusLst = Share.Global.OptionLst.EmployStatusOptLst.Options;
                return _EmployStatusLst;
            }
            set { Set(() => EmployStatusLst, ref _EmployStatusLst, value); }
        }

        public List<Share.Models.CountryCodeModel> CountryData { get { return SysInfo.CountryCode; } }

        private List<Share.Models.Option> _IsListedCompanyLst = new List<Share.Models.Option>();
        public List<Share.Models.Option> IsListedCompanyOptLst {
            get {
                if (_IsListedCompanyLst.Count == 0)
                    _IsListedCompanyLst = Share.Global.OptionLst.YesNoOptLst.Options;
                return _IsListedCompanyLst;
            }
            set { Set(() => IsListedCompanyOptLst, ref _IsListedCompanyLst, value); }
        }

        private List<Share.Models.Option> _ScaleOptLst = new List<Share.Models.Option>();
        public List<Share.Models.Option> ScaleOptLst {
            get {
                if (_ScaleOptLst.Count == 0)
                    _ScaleOptLst = Share.Global.OptionLst.ScaleOptLst.Options;
                return _ScaleOptLst;
            }
            set { Set(() => ScaleOptLst, ref _ScaleOptLst, value); }
        }

        private List<Share.Models.Option> _EnterpriseTypeOptLst = new List<Share.Models.Option>();
        public List<Share.Models.Option> EnterpriseTypeOptLst {
            get {
                if (_EnterpriseTypeOptLst.Count == 0)
                    _EnterpriseTypeOptLst = Share.Global.OptionLst.EnterpriseTypeOptLst.Options;
                return _EnterpriseTypeOptLst;
            }
            set { Set(() => EnterpriseTypeOptLst, ref _EnterpriseTypeOptLst, value); }
        }

        private List<Share.Models.Option> _BusinessOperationsOptLst = new List<Share.Models.Option>();
        public List<Share.Models.Option> BusinessOperationsOptLst {
            get {
                if (_BusinessOperationsOptLst.Count == 0)
                    _BusinessOperationsOptLst = Share.Global.OptionLst.BusinessOperationsOptLst.Options;
                return _BusinessOperationsOptLst;
            }
            set { Set(() => BusinessOperationsOptLst, ref _BusinessOperationsOptLst, value); }
        }

        private List<Share.Models.Option> _TurnoverOptLst = new List<Share.Models.Option>();
        public List<Share.Models.Option> TurnoverOptLst {
            get {
                if (_TurnoverOptLst.Count == 0)
                    _TurnoverOptLst = Share.Global.OptionLst.TurnoverOptLst.Options;
                return _TurnoverOptLst;
            }
            set { Set(() => TurnoverOptLst, ref _TurnoverOptLst, value); }
        }
        private List<Share.Models.Option> _HasProofAssetsLst = new List<Share.Models.Option>();
        public List<Share.Models.Option> HasProofAssetsLst {
            get {
                if (_HasProofAssetsLst.Count == 0)
                    _HasProofAssetsLst = Share.Global.OptionLst.HasNotOptLst.Options;
                return _HasProofAssetsLst;
            }
            set { Set(() => HasProofAssetsLst, ref _HasProofAssetsLst, value); }
        }



        private UcNationViewModel __UcNationCompVM;

        public UcNationViewModel UcNationCompVM {
            get {
                if (__UcNationCompVM == null) {
                    __UcNationCompVM = new UcNationViewModel();
                }
                return __UcNationCompVM;
            }
        }

        private GetEAgentMDCompInfo_ByRowIDResult _GetEAgentMDCompInfoRst;
        public GetEAgentMDCompInfo_ByRowIDResult GetEAgentMDCompInfoRst {
            get {
                if (_GetEAgentMDCompInfoRst == null)
                    _GetEAgentMDCompInfoRst = new GetEAgentMDCompInfo_ByRowIDResult() {
                        wListedNo = "",
                        wIsListed = 'N',
                        RowID = 0,
                        wBlock = "",
                        wBuilding = "",
                        wBusiness = "",
                        wCityCode = "",
                        wCompAsset = "",
                        wCompName = "",
                        wCompNationality = "",
                        wCompScale = "",
                        wCompType = "",
                        wCountyCode = "",
                        wEstablishment = "",
                        wFloor = "",
                        wHasAssetCert = 'N',
                        wHouse = "",
                        wNationality = "",
                        wPosition = "",
                        wPostCode = "",
                        wProvinceCode = "",
                        wRefRID = 0,
                        wStreetCode = "",
                        wWorkInfo = "",
                        RecordState = "N",
                        wBusinessType = "",
                        wBusinessCategory = "",
                        wDialCode = "",
                        wTel = "",
                        //wUpdBy = null,
                        //wUpdDt = null,
                        wCountryCode = "",
                        wStatus = 'A',
                        wUpdDt = DateTime.UtcNow.AddHours(8)
                    };
                return _GetEAgentMDCompInfoRst;
            }
            set {
                Set(() => GetEAgentMDCompInfoRst, ref _GetEAgentMDCompInfoRst, value);
            }
        }

        private int _wCompYears = 0;
        public int wCompYears {
            get { return _wCompYears; }
            set {
                Set(() => wCompYears, ref _wCompYears, value);
            }
        }

        private string _CompDialCode;
        public string CompDialCode {
            get {

                return _CompDialCode;
            }
            set { Set(() => CompDialCode, ref _CompDialCode, value); }
        }

        private string _UpdDt;
        public string UpdDt {
            get {

                return _UpdDt;
            }
            set { Set(() => UpdDt, ref _UpdDt, value); }
        }


        #endregion

        #region command
        public ICommand _ChangeEstablishmentCommand;

        public ICommand ChangeEstablishmentCommand {
            get {
                if (_ChangeEstablishmentCommand == null) {
                    _ChangeEstablishmentCommand = new RelayCommand(() => this.OnChangeEstablishmentCommand(), () => true);
                }

                return _ChangeEstablishmentCommand;
            }
        }

        private RelayCommand __SubmitCommand;
        public RelayCommand SubmitCommand {
            get {
                return __SubmitCommand ??
                       (__SubmitCommand =
                           new RelayCommand(() => SubmitData())
                       );
            }
        }

        private RelayCommand __CancelCommand;
        public RelayCommand CancelCommand {
            get {
                return __CancelCommand ??
                       (__CancelCommand =
                           new RelayCommand(() => PopupClose(false))
                       );
            }
        }


        #endregion

        #region public function
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPMDAGENTCOMPINFO;
            ModuleTitle = "";
            this.TitleName = "";
            base.Set_ViewModel();
        }

        public override void Preload() {
            InitControl();
            LoadData();
            base.Preload();
        }

        //public override bool Before_SaveCommand() {
        //    GetEAgentMDCompInfoRst.wCompNationality = UcNationCompVM.EnteredCountry.wCountryCode;
        //    GetEAgentMDCompInfoRst.wNationality = UcNationCompVM.EnteredCountry.wCountryCode;
        //    GetEAgentMDCompInfoRst.wProvinceCode = UcNationCompVM.EnteredProvince.wCountryCode;
        //    GetEAgentMDCompInfoRst.wCityCode = UcNationCompVM.EnteredCity.wCountryCode;
        //    GetEAgentMDCompInfoRst.wCountyCode = UcNationCompVM.EnteredCounty.wCountryCode;
        //    return base.Before_SaveCommand();
        //}

        //public override void Run_SaveCommand() {
        //    //SaveData();
        //    base.Run_SaveCommand();
        //}

        #endregion

        #region private function
        private void InitControl() {
            UcNationCompVM.LoadNationData(string.Empty, string.Empty, string.Empty, string.Empty);
        }

        private void OnChangeEstablishmentCommand() {
            int a = 0;
            if (int.TryParse(GetEAgentMDCompInfoRst.wEstablishment, out a))
                wCompYears = DateTime.Now.Year - Convert.ToInt32(GetEAgentMDCompInfoRst.wEstablishment);
        }

        private async void LoadData() {
            try {
                IsBusy = true;
                if (ParamIn != null) {

                    if (ParamIn.bActionType == ActionType.UPDATE) {
                        GetEAgentMDCompInfoResult _model = (GetEAgentMDCompInfoResult)ParamIn.bData;
                        GetEAgentMDCompInfoRst.wListedNo = _model.wListedNo;
                        GetEAgentMDCompInfoRst.wIsListed = _model.wIsListed;
                        GetEAgentMDCompInfoRst.RowID = _model.RowID;
                        GetEAgentMDCompInfoRst.wBlock = _model.wBlock;
                        GetEAgentMDCompInfoRst.wBuilding = _model.wBuilding;
                        GetEAgentMDCompInfoRst.wBusiness = _model.wBusiness;
                        GetEAgentMDCompInfoRst.wCityCode = _model.wCityCode;
                        GetEAgentMDCompInfoRst.wCompAsset = _model.wCompAsset;
                        GetEAgentMDCompInfoRst.wCompName = _model.wCompName;
                        GetEAgentMDCompInfoRst.wCompNationality = _model.wCompNationality;
                        GetEAgentMDCompInfoRst.wCompScale = _model.wCompScale;
                        GetEAgentMDCompInfoRst.wCompType = _model.wCompType;
                        GetEAgentMDCompInfoRst.wCountyCode = _model.wCountyCode;
                        GetEAgentMDCompInfoRst.wEstablishment = _model.wEstablishment;
                        GetEAgentMDCompInfoRst.wFloor = _model.wFloor;
                        GetEAgentMDCompInfoRst.wHasAssetCert = _model.wHasAssetCert;
                        GetEAgentMDCompInfoRst.wHouse = _model.wHouse;
                        GetEAgentMDCompInfoRst.wNationality = _model.wNationality;
                        GetEAgentMDCompInfoRst.wPosition = _model.wPosition;
                        GetEAgentMDCompInfoRst.wPostCode = _model.wPostCode;
                        GetEAgentMDCompInfoRst.wProvinceCode = _model.wProvinceCode;
                        GetEAgentMDCompInfoRst.wRefRID = _model.wRefRID;
                        GetEAgentMDCompInfoRst.wStreetCode = _model.wStreetCode;
                        GetEAgentMDCompInfoRst.wWorkInfo = _model.wWorkInfo;
                        GetEAgentMDCompInfoRst.RecordState = _model.RecordState;
                        GetEAgentMDCompInfoRst.wBusinessType = _model.wBusinessType;
                        GetEAgentMDCompInfoRst.wBusinessCategory = _model.wBusinessCategory;
                        UcNationCompVM.LoadNationData(GetEAgentMDCompInfoRst.wNationality ?? "", GetEAgentMDCompInfoRst.wProvinceCode ?? "", GetEAgentMDCompInfoRst.wCityCode ?? "", GetEAgentMDCompInfoRst.wCountyCode ?? "");
                        GetEAgentMDCompInfoRst.wDialCode = _model.wDialCode;
                        GetEAgentMDCompInfoRst.wTel = _model.wTel;
                        //GetEAgentMDCompInfoRst.wUpdBy = null;
                        //GetEAgentMDCompInfoRst.wUpdDt = null;
                        GetEAgentMDCompInfoRst.wCountryCode = _model.wCountryCode;
                        GetEAgentMDCompInfoRst.wStatus = _model.wStatus;
                        GetEAgentMDCompInfoRst.wRemark = _model.wRemark;
                        GetEAgentMDCompInfoRst.wRegisteredFund = _model.wRegisteredFund;
                        GetEAgentMDCompInfoRst.UpdCName = _model.UpdCName;
                        GetEAgentMDCompInfoRst.wUpdDt = _model.wUpdDt;
                        UpdDt = _model.wUpdDt.ToString("yyyy-MM-dd hh:mm:ss");

                        this.CompDialCode = GetEAgentMDCompInfoRst.wCountryCode + "," + GetEAgentMDCompInfoRst.wDialCode;


                        if (GetEAgentMDCompInfoRst.wEstablishment != "") {
                            wCompYears = DateTime.Now.Year - Convert.ToInt32(GetEAgentMDCompInfoRst.wEstablishment);
                        }
                    } else if (ParamIn.bActionType == ActionType.INSERT) {
                        GetEAgentMDCompInfoRst = new GetEAgentMDCompInfo_ByRowIDResult() {
                            wListedNo = "",
                            wIsListed = 'N',
                            RowID = DateTime.Now.ToFileTime(),
                            wBlock = "",
                            wBuilding = "",
                            wBusiness = "",
                            wCityCode = "",
                            wCompAsset = "",
                            wCompName = "",
                            wCompNationality = "",
                            wCompScale = "",
                            wCompType = "",
                            wCountyCode = "",
                            wEstablishment = "",
                            wFloor = "",
                            wHasAssetCert = 'N',
                            wHouse = "",
                            wNationality = "",
                            wPosition = "",
                            wPostCode = "",
                            wProvinceCode = "",
                            wRefRID = ParamIn.bRowID,
                            wStreetCode = "",
                            wWorkInfo = "",
                            RecordState = "I",
                            wBusinessType = "",
                            wBusinessCategory = "",
                            wDialCode = "",
                            wTel = "",
                            //wUpdBy = null,
                            //wUpdDt = null,
                            wCountryCode = "",
                            wStatus = 'A',
                            wUpdDt = DateTime.UtcNow.AddHours(8)
                        };
                        UpdDt = "";
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError);
                }

            } catch (Exception) {

                throw;

            } finally {
                IsBusy = false;
            }
        }

        private void SubmitData() {
            try {
                IsBusy = true;
                if (ParamIn != null) {
                    if (string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wBusinessType)) {
                        ShowMessage(DialogType.Caution, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtJobType);
                        return;
                    }

                    if (string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wBusinessCategory)) {
                        ShowMessage(DialogType.Caution, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtJobCategory);
                        return;
                    }

                    //  List<GetEAgentMDCompInfoResult> _CompLst = new List<GetEAgentMDCompInfoResult>();
                    if (ParamIn.bActionType == ActionType.INSERT) {
                        GetEAgentMDCompInfoRst.wRefRID = ParamIn.bRowID;
                        GetEAgentMDCompInfoRst.RecordState = "I";
                    } else if (ParamIn.bActionType == ActionType.UPDATE) {
                        GetEAgentMDCompInfoResult _model = (GetEAgentMDCompInfoResult)ParamIn.bData;
                        if (_model.RecordState == "N") {
                            GetEAgentMDCompInfoRst.RowID = _model.RowID;
                            GetEAgentMDCompInfoRst.wRefRID = _model.wRefRID; ;
                            GetEAgentMDCompInfoRst.RecordState = "U";
                        }
                    }

                    if (!string.IsNullOrEmpty(CompDialCode)) {
                        string[] _CompDial = CompDialCode.Split(',');
                        GetEAgentMDCompInfoRst.wCountryCode = _CompDial[0];


                        if (_CompDial.Count() == 1)
                            GetEAgentMDCompInfoRst.wDialCode = _CompDial[0];
                        else
                            GetEAgentMDCompInfoRst.wDialCode = _CompDial[1];
                    }

                    GetEAgentMDCompInfoResult GetEAgentMDCompInfoRst2 = new GetEAgentMDCompInfoResult() {
                        wListedNo = !string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wListedNo) ? GetEAgentMDCompInfoRst.wListedNo : "",
                        wIsListed = GetEAgentMDCompInfoRst.wIsListed,
                        RowID = GetEAgentMDCompInfoRst.RowID,
                        wBlock = !string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wBlock) ? GetEAgentMDCompInfoRst.wBlock : "",
                        wBuilding = !string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wBuilding) ? GetEAgentMDCompInfoRst.wBuilding : "",
                        wBusiness = !string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wBusiness) ? GetEAgentMDCompInfoRst.wBusiness : "",
                        wCityCode = !string.IsNullOrEmpty(UcNationCompVM.EnteredCity.wCountryCode) ? UcNationCompVM.EnteredCity.wCountryCode : "",
                        wCompAsset = !string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wCompAsset) ? GetEAgentMDCompInfoRst.wCompAsset : "",
                        wCompName = !string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wCompName) ? GetEAgentMDCompInfoRst.wCompName : "",
                        wCompNationality = !string.IsNullOrEmpty(UcNationCompVM.EnteredCountry.wCountryCode) ? UcNationCompVM.EnteredCountry.wCountryCode : "",
                        wCompScale = !string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wCompScale) ? GetEAgentMDCompInfoRst.wCompScale : "",
                        wCompType = !string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wCompType) ? GetEAgentMDCompInfoRst.wCompType : "",
                        wCountyCode = !string.IsNullOrEmpty(UcNationCompVM.EnteredCounty.wCountryCode) ? UcNationCompVM.EnteredCounty.wCountryCode : "",
                        wEstablishment = !string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wEstablishment) ? GetEAgentMDCompInfoRst.wEstablishment : "",
                        wFloor = !string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wFloor) ? GetEAgentMDCompInfoRst.wFloor : "",
                        wHasAssetCert = GetEAgentMDCompInfoRst.wHasAssetCert,
                        wHouse = !string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wHouse) ? GetEAgentMDCompInfoRst.wHouse : "",
                        wNationality = !string.IsNullOrEmpty(UcNationCompVM.EnteredCountry.wCountryCode) ? UcNationCompVM.EnteredCountry.wCountryCode : "",
                        wPosition = !string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wPosition) ? GetEAgentMDCompInfoRst.wPosition : "",
                        wPostCode = !string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wPostCode) ? GetEAgentMDCompInfoRst.wPostCode : "",
                        wProvinceCode = !string.IsNullOrEmpty(UcNationCompVM.EnteredProvince.wCountryCode) ? UcNationCompVM.EnteredProvince.wCountryCode : "",
                        wRefRID = GetEAgentMDCompInfoRst.wRefRID,
                        wStreetCode = !string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wStreetCode) ? GetEAgentMDCompInfoRst.wStreetCode : "",
                        wWorkInfo = !string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wWorkInfo) ? GetEAgentMDCompInfoRst.wWorkInfo : "",
                        RecordState = GetEAgentMDCompInfoRst.RecordState,
                        wBusinessType = !string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wBusinessType) ? GetEAgentMDCompInfoRst.wBusinessType : "",
                        wBusinessCategory = !string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wBusinessCategory) ? GetEAgentMDCompInfoRst.wBusinessCategory : "",
                        wDialCode = !string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wDialCode) ? GetEAgentMDCompInfoRst.wDialCode : "",
                        wTel = !string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wTel) ? GetEAgentMDCompInfoRst.wTel : "",
                        wRemark = !string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wRemark) ? GetEAgentMDCompInfoRst.wRemark : "",
                        wRegisteredFund = GetEAgentMDCompInfoRst.wRegisteredFund,
                        //wUpdBy = ParamIn.bUpdBy,
                        wUpdDt = DateTime.UtcNow.AddHours(8),
                        wCountryCode = !string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wCountryCode) ? GetEAgentMDCompInfoRst.wCountryCode : "",
                        wStatus = 'A'
                    };
                    if (GetEAgentMDCompInfoRst2 != null && ParamIn.bActionType == ActionType.INSERT) {
                        ParamOut = new ModelBase() { bData = GetEAgentMDCompInfoRst2, bActionType = ActionType.INSERT };
                        Run_CloseCommand(PopupResultType.Success);
                    } else if (GetEAgentMDCompInfoRst2 != null && ParamIn.bActionType == ActionType.UPDATE) {
                        ParamOut = new ModelBase() { bData = GetEAgentMDCompInfoRst2, bActionType = ActionType.UPDATE };
                        Run_CloseCommand(PopupResultType.Success);
                    }
                } else {
                    Run_CloseCommand(PopupResultType.Cancel);
                }

            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            } finally {
                IsBusy = false;
            }
        }
        #endregion
    }
}
