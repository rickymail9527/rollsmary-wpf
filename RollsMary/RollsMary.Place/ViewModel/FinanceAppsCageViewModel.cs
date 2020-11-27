using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using RollsMary.Share.Models;
using RollsMary.Share.Global.OptionLst;


namespace RollsMary.Place.ViewModel {
    public class FinanceAppsCageViewModel : ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<FinanceAppsCageViewModel>(TypeKey);
        }

        #region private properties

        private IPlaceRepository __repository;
        private long __rowId;
        private int? __compNo;

        #endregion private properties

        #region constructor

        public FinanceAppsCageViewModel() {
            __repository = new PlaceRepository();
        }

        #endregion constructor

        #region getter and setter

        private UcCompanyViewModel _UcCompanyVM;
        public UcCompanyViewModel UcCompanyVM {
            get {
                if (_UcCompanyVM == null) {
                    _UcCompanyVM = new UcCompanyViewModel();
                    _UcCompanyVM.IsShowAllCompany = false;
                    _UcCompanyVM.IsShowComp = false;
                    _UcCompanyVM.IsShowLocation = false;
                    _UcCompanyVM.IsShowCurrCode = false;
                    _UcCompanyVM.wIsEnabled = false;
                    _UcCompanyVM.wCompanyText = Lang.global_txtCompNo;
                }
                return _UcCompanyVM;
            }
        }

        List<Option> __currCodeList = new List<Option>();
        public List<Option> CurrCodeList {
            get { return __currCodeList; }
            set { Set(() => CurrCodeList, ref __currCodeList, value); }
        }


        private GetFinanceAppsCage_ByRowIdResult _CageResult;
        public GetFinanceAppsCage_ByRowIdResult CageResult {
            get { return _CageResult; }
            set { Set(() => CageResult, ref _CageResult, value); }
        }

        public string LangTypeRid {
            get { return (CageResult != null) ? CageResult.Lang : ""; }
            set {
                if (CageResult != null)
                    CageResult.Lang = value;
                RaisePropertyChanged("LangTypeRid");
                RaisePropertyChanged("CageResult");
            }

        }

        private bool _IsEdit = true;
        public bool IsEdit { get { return _IsEdit; } set { Set(() => IsEdit, ref _IsEdit, value); } }


        #endregion getter and setter

        #region ICommand



        #endregion ICommand

        #region public function

        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.TABLETRAN;
            SetDtlTitleName(Lang.global_txtVIPRoom);
            base.Set_ViewModel();
        }

        public override void Preload() {
            switch (PageActionType) {
                case ActionType.INSERT:
                    if (ParamIn.bData is GetFinanceAppsCageInfoResult) {
                        var _obj = ParamIn.bData as GetFinanceAppsCageInfoResult;
                        CageResult = new GetFinanceAppsCage_ByRowIdResult() {
                            CompNo = _obj.CompNo,
                            CageCodeIn = _obj.CageCodeIn,
                            CageAddress = _obj.CageAddress,
                            CageDesc = _obj.CageDesc,
                            CageName = _obj.CageName,
                            Lang = _obj.Lang,
                            SysStatus = "A"
                        };

                        UcCompanyVM.wCageCodeIn = _obj.CageCodeIn;
                        UcCompanyVM.wCompNo = _obj.CompNo;
                    }
                    Set_CommandEnable(CommandLst.DelCommand, false);
                    break;

                case ActionType.EDIT:
                    if (ParamIn != null) {
                        __rowId = ParamIn.bRowID;
                        __compNo = ParamIn.bData as int?;
                        LoadData();
                    }
                    break;
            }

            base.Preload();
        }

        public override bool Before_SaveCommand() {
            /*
            保存前檢查CageCodeIn
            */
            if (string.IsNullOrEmpty(CageResult.CageCodeIn)) {
                ShowMessage(DialogType.Caution, Lang.txtErrorRoomCName);
                return false;
            }
            if (string.IsNullOrEmpty(CageResult.CageName)) {
                ShowMessage(DialogType.Caution, Lang.txtErrorVIPRoomCName);
                return false;
            }
            if (string.IsNullOrEmpty(CageResult.Lang)) {
                ShowMessage(DialogType.Caution, Lang.txtErrorVIPRoomLang);
                return false;
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        #endregion public function

        #region private function

        private async void LoadData() {

            GetByRowIdRt _rt = new GetByRowIdRt() { RowID = __rowId };
            GetFinanceAppsCage_ByRowIdRp _u = await __repository.GetFinanceAppsCage_ByRowId(_rt);
            if (_u.msg == "OK") {
                CageResult = _u.wLst.FirstOrDefault();
                UcCompanyVM.wCageCodeIn = CageResult.CageCodeIn;
                UcCompanyVM.wCompNo = CageResult.CompNo;

            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
            IsEdit = false;
            LangTypeRid = CageResult.Lang;

            //顯示公司
            if (CageResult != null) {
                _UcCompanyVM.SelectedCompany = _UcCompanyVM.CompanyResult.Where(r => r.wCompNo == CageResult.CompNo).FirstOrDefault();

            }
            string _currCodeAvailable = LoginInfo.wCurrCodeAvailable;
            if (LoginInfo.wCompLocationGrp == "mac01") {
                _currCodeAvailable += ",HKD";
                _currCodeAvailable += ",CNY";
            } else {
                _currCodeAvailable += ",CNY"; // oversea, if R card, then 'RMB'
            }

            string[] _includeCurrCode = _currCodeAvailable.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
            CurrCodeLst _currCodeTypeLst = new CurrCodeLst();
            CurrCodeList = CurrCodeLst.Options.OrderBy(p => p.Title).Where(q => _includeCurrCode.Contains(q.Key)).Distinct().ToList();
        }

        private async void SaveData() {
            List<GetFinanceAppsCage_ByRowIdResult> _tables = new List<GetFinanceAppsCage_ByRowIdResult>();

            _tables.Add(CageResult);
            List<RollsMary.Place.PlaceService.GetFinanceAppsCageInfoResult> lst = new List<RollsMary.Place.PlaceService.GetFinanceAppsCageInfoResult>();

            GetFinanceAppsCageInfoResult item = new GetFinanceAppsCageInfoResult() {
                RowID = PageActionType == ActionType.INSERT ? 0 : CageResult.RowID,
                CageAddress = CageResult.CageAddress ?? "",
                CageDesc = CageResult.CageDesc ?? "",
                CageCodeIn = CageResult.CageCodeIn,
                CageName = CageResult.CageName,
                CompNo = CageResult.CompNo,
                Lang = CageResult.Lang,
                SysStatus = CageResult.SysStatus,
                UpdBy = base.UpdateUserRid ?? 0,
                UpdDt = DateTime.Now,
                RecordState = (PageActionType == ActionType.INSERT ? "I" : "U")
            };
            lst.Add(item);

            SetFinanceAppsCageInfoRt _rt = new SetFinanceAppsCageInfoRt() {
                pLst = lst.ToArray(),
                bActionType = PageActionType == ActionType.INSERT ? 'I' : 'U',
                bMainCompNo = LoginInfo.wCompMainNo
            };
            SetFinanceAppsCageInfoRp _u = __repository.SetFinanceAppsCageInfo(_rt);
            if (_u.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _u.msg);
            }
        }

        #endregion private function
    }
}
