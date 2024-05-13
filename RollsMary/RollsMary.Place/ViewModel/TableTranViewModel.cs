using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System.Windows;
using System;
using System.Collections.Generic;
using System.Linq;
using RollsMary.Share.Models;
using RollsMary.Share.Global.OptionLst;


namespace RollsMary.Place.ViewModel {
    public class TableTranViewModel : ViewModelBase {
        public override void Cleanup() {

            if (UcPhotoVM1 != null) {
                UcPhotoVM1.ClearPhoto();
            }

            base.Cleanup();
            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TableTranViewModel>(TypeKey);
        }

        #region private properties

        private IPlaceRepository __repository;
        private long __rowId;
        private int? __compNo;


        #endregion private properties

        #region constructor

        public TableTranViewModel() {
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
                    //2024-04-23 Osborn fix, 多場館時無法選擇
                    _UcCompanyVM.wIsEnabled = true;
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


        private GetTable_ByRowIdResult _TableResult;
        public GetTable_ByRowIdResult TableResult { get { return _TableResult; } set { Set(() => TableResult, ref _TableResult, value); } }

        public long GameTypeRid {
            get { return (TableResult != null) ? TableResult.wGameRid : 0; }
            set {
                if (TableResult != null)
                    TableResult.wGameRid = value;
                RaisePropertyChanged("GameTypeRid");
                RaisePropertyChanged("TableResult");
            }

        }

        private UcPhotoViewModel _ucPhotoVM1;

        public UcPhotoViewModel UcPhotoVM1 {
            get {
                if (_ucPhotoVM1 == null) {
                    _ucPhotoVM1 = new UcPhotoViewModel(Lang.txtUploadPhoto, FileCategory.FINANCEAPPSCAGEINFO.ToString(), "mTable", null, FileType.PHOTO.ToString(), true);
                    _ucPhotoVM1.borderThickness = 0;
                    _ucPhotoVM1.IsUseWaterMark = true;
                    _ucPhotoVM1.isVisReadOnly = Visibility.Visible;
                    _ucPhotoVM1.IsAutoSave = false;
                }
                return _ucPhotoVM1;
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
            SetDtlTitleName(Lang.global_txtGambleTable);
            base.Set_ViewModel();
        }

        public override void Preload() {

            LoadData();
            base.Preload();
        }

        public override bool Before_SaveCommand() {
            /*
            保存前檢查房號,枱號
            */
            if (string.IsNullOrEmpty(TableResult.wRoomCName)) {
                ShowMessage(DialogType.Caution, Lang.txtErrorRoomCName);
                return false;
            }
            if (string.IsNullOrEmpty(TableResult.wTableCName)) {
                ShowMessage(DialogType.Caution, Lang.txtErrorTableCName);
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
            //"EMPTY"
            if (PageActionType == ActionType.INSERT) {
                if (ParamIn.bData is GetTableResult) {
                    var _obj = ParamIn.bData as GetTableResult;
                    TableResult = new GetTable_ByRowIdResult() {
                        wCompNo = _obj.wCompNo ?? 0,
                        wCageCodeIn = _obj.wCageCodeIn,
                        wStatus = 'O',
                        wOccupiedRoom = 'N',
                        wUsagedStatus = "EMPTY"
                    };
                    UcCompanyVM.wCageCodeIn = _obj.wCageCodeIn;
                    UcCompanyVM.wCompNo = _obj.wCompNo ?? 0;
                };
                UcPhotoVM1.IsAutoSave = false;
                UcPhotoVM1.isVisReadOnly = Visibility.Visible;
                // UcPhotoVM1.wRefRID = 0;

            } else {
                if (ParamIn != null) {
                    __rowId = ParamIn.bRowID;
                }
                GetByRowIdRt _rt = new GetByRowIdRt() { RowID = __rowId };
                GetTable_ByRowIdRp _u = await __repository.GetTable_ByRowId(_rt);
                if (_u.msg == "OK") {
                    TableResult = _u.wLst.FirstOrDefault();
                    UcCompanyVM.wCageCodeIn = TableResult.wCageCodeIn;
                    UcCompanyVM.wCompNo = TableResult.wCompNo;

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
                IsEdit = false;
                GameTypeRid = TableResult.wGameRid;
                UcPhotoVM1.wRefRID = __rowId;
            }
            //顯示公司
            if (TableResult != null) {
                _UcCompanyVM.SelectedCompany = _UcCompanyVM.CompanyResult.Where(r => r.wCompNo == TableResult.wCompNo).FirstOrDefault();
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
            List<GetTable_ByRowIdResult> _tables = new List<GetTable_ByRowIdResult>();
            TableResult.wUpdBy = base.UpdateUserRid ?? 0;
            TableResult.wUpdDt = DateTime.Now;
            bool _PhotoSaveResult = false;

            _tables.Add(TableResult);
            SetTableRt _rt = new SetTableRt() {

                pData = _tables.ToArray(),
                bActionType = PageActionType == ActionType.INSERT ? 'I' : 'U',
                bMainCompNo = LoginInfo.wCompMainNo,
            };

            SetTableRp _u = await __repository.SetTable(_rt);
            if (_u.msg == "OK") {
                if (UcPhotoVM1.NewPhoto == true) {
                    _PhotoSaveResult = UcPhotoVM1.SaveFile(_u.wLst.RowID.ToString(), base.UpdateUserRid);
                }

                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                Run_CloseCommand(PopupResultType.Success);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _u.msg);
            }
        }

        #endregion private function
    }
}
