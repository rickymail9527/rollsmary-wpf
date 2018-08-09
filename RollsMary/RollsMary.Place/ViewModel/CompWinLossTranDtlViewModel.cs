using GalaSoft.MvvmLight.Command;
using RollsMary.Place.Model;
using RollsMary.Place.PlaceService;
using RollsMary.Place.Service;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Windows.Input;

namespace RollsMary.Place.ViewModel {
    public class CompWinLossTranDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CompWinLossTranDtlViewModel>(TypeKey);
        }

        private PlaceRepository _repository = new PlaceRepository();

        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.COMPWINLOSSTRANDTL;
            SetDtlTitleName(Lang.typeCOMPWINLOSSTRANDTL_Core);
            //@@ ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            CompWinLossTranDtl = new DataList<GetCompWinLossTranDtl_ByCompWLTranRIDResult>();
            CompWinLossTranDtl_Display = new List<CompWinLossTranDtlModel>();

            if (ParamIn != null && (GetCompWinLossTranResult)ParamIn.bData != null) {
                CompWinLossTranResult = (GetCompWinLossTranResult)ParamIn.bData;
                wDate = ParamIn.bActionType == ActionType.EDIT ? CompWinLossTranResult.wDate : DateTime.Today;
            }

            base.Preload();
        }

        public ICommand _AddCompWinLossTranDtl;
        public ICommand AddCompWinLossTranDtl {
            get {
                if (_AddCompWinLossTranDtl == null) {
                    _AddCompWinLossTranDtl = new RelayCommand(
                       () => this.OnAddCompWinLossTranDtlCommand(),
                      () => true);
                }
                return _AddCompWinLossTranDtl;
            }
        }

        public ICommand _DelCompWinLossTranDtl;
        public ICommand DelCompWinLossTranDtl {
            get {
                if (_DelCompWinLossTranDtl == null) {
                    //_DelCompWinLossTranDtl = new RelayCommand<CompWinLossTranDtlModel>(
                    //   (param) => this.OnDelCompWinLossTranDtlCommand(param));
                    _DelCompWinLossTranDtl = new RelayCommand<object>((param) => this.OnDelCompWinLossTranDtlCommand(param),
                    (param) => true);
                }
                return _DelCompWinLossTranDtl;
            }
        }

        //private ICommand _FxRate;
        //public ICommand FxRate {
        //    get {
        //        if (_FxRate == null) {
        //            _FxRate = new RelayCommand<object>(FxRate_LostFocus);
        //        }
        //        return _FxRate;
        //    }
        //}

        private ICommand __WinLossAmt;
        public ICommand WinLossAmt {
            get {
                if (__WinLossAmt == null) {
                    __WinLossAmt = new RelayCommand<object>(WinLossAmt_LostFocus);
                }
                return __WinLossAmt;
            }
        }

        private ICommand __BuyChipAmt;
        public ICommand BuyChipAmt {
            get {
                if (__BuyChipAmt == null) {
                    __BuyChipAmt = new RelayCommand<object>(BuyChipAmt_LostFocus);
                }
                return __BuyChipAmt;
            }
        }

        private ICommand __CasinoWinLossAmt;
        public ICommand CasinoWinLossAmt {
            get {
                if (__CasinoWinLossAmt == null) {
                    __CasinoWinLossAmt = new RelayCommand<object>(CasinoWinLossAmt_LostFocus);
                }
                return __CasinoWinLossAmt;
            }
        }

        #region Get Set
        private GetCompWinLossTranResult _CompWinTranResult;
        public GetCompWinLossTranResult CompWinLossTranResult {
            get { return _CompWinTranResult; }
            set { Set(() => CompWinLossTranResult, ref _CompWinTranResult, value); }
        }

        private GetCompWinLossTranDtl_ByCompWLTranRIDResult _CompWinLossTranDtlResult;
        public GetCompWinLossTranDtl_ByCompWLTranRIDResult CompWinLossTranDtlResult { get { return _CompWinLossTranDtlResult; } set { Set(() => CompWinLossTranDtlResult, ref _CompWinLossTranDtlResult, value); } }

        private DataList<GetCompWinLossTranDtl_ByCompWLTranRIDResult> __CompWinLossTranDtl;
        public DataList<GetCompWinLossTranDtl_ByCompWLTranRIDResult> CompWinLossTranDtl {
            get { return __CompWinLossTranDtl; }
            set {
                Set(() => CompWinLossTranDtl, ref __CompWinLossTranDtl, value);
            }
        }
        private List<GetCompWinLossTranDtl_ByCompWLTranRIDResult> DelCompWinLossTranDtlLst = new List<GetCompWinLossTranDtl_ByCompWLTranRIDResult>();

        private List<CompWinLossTranDtlModel> __CompWinLossTranDtl_Display;
        public List<CompWinLossTranDtlModel> CompWinLossTranDtl_Display {
            get { return __CompWinLossTranDtl_Display; }
            set {
                Set(() => CompWinLossTranDtl_Display, ref __CompWinLossTranDtl_Display, value);
            }
        }

        public List<Share.Models.CountryCodeModel> CountryData { get { return SysInfo.CountryCode; } }

        private DateTime __wDate;
        public DateTime wDate {
            get { return __wDate; }
            set {
                Set(() => wDate, ref __wDate, value);
                if (wDate != DateTime.MinValue) {
                    DelCompWinLossTranDtlLst.Clear();
                    LoadCompWinLossTranDtl();
                }
            }
        }

        //private DateTime __wRecordDate;
        //public DateTime wRecordDate {
        //    get { return __wRecordDate; }
        //    set {
        //        Set(() => wRecordDate, ref __wRecordDate, value);
        //    }
        //}

        #endregion Get Set

        #region Input Editable
        private bool _IsGroup = true;
        public bool IsGroup {
            get {
                return _IsGroup;
            }
            set {
                _IsGroup = value;
                RaisePropertyChanged("IsGroup");
            }
        }
        private bool _CompEditable = true;
        public bool CompEditable {
            get {
                return _CompEditable;
            }
            set {
                _CompEditable = value;
                RaisePropertyChanged("CompEditable");
            }
        }
        private bool _TranDtlEditable = true;
        public bool TranDtlEditable {
            get {
                return _TranDtlEditable;
            }
            set {
                _TranDtlEditable = value;
                RaisePropertyChanged("TranDtlEditable");
            }
        }

        private List<GetCompWinLossTranDtl_ByCompWLTranRIDResult> tmpData { get; set; }

        #endregion

        private void OnAddCompWinLossTranDtlCommand() {
            CompWinLossTranDtl_Display.Add(new CompWinLossTranDtlModel() { wCompWLTranRowID = (CompWinLossTranResult.RowID == null ? 0 : CompWinLossTranResult.RowID ?? 0) });
        }

        public override void Run_AddCommand() {
            CompWinLossTranDtl_Display.Add(new CompWinLossTranDtlModel() {
                wChipType = "A",
                wCurrCode = "HKD",
                wBuyChipAmt = decimal.Zero,
                wRollingAmt = decimal.Zero,
                wWinLossAmt = decimal.Zero,
                wCasinoWinLossAmt = decimal.Zero
                //wFxRate = 1,
                //wSettleCurrCode = _UcCompanyVM.wCurrCode
            });


            CompWinLossTranDtl.Add(new GetCompWinLossTranDtl_ByCompWLTranRIDResult() {
                wChipType = "A",
                wCurrCode = "HKD",
                wBuyChipAmt = decimal.Zero,
                wRollingAmt = decimal.Zero,
                wWinLossAmt = decimal.Zero,
                wCasinoWinLossAmt = decimal.Zero,
                wCompNo = 0,
                wCageCodeIn = "",
                wEditable = 1,
                wCompEditable = true
                //wFxRate = 1,
                //wSettleCurrCode = _UcCompanyVM.wCurrCode
            });
            base.Run_AddCommand();
        }

        private void OnDelCompWinLossTranDtlCommand(object pData) {
            GetCompWinLossTranDtl_ByCompWLTranRIDResult item = pData as GetCompWinLossTranDtl_ByCompWLTranRIDResult;
            CompWinLossTranDtl.Remove(item);
            if (item.RowID != 0)
                DelCompWinLossTranDtlLst.Add(item);
        }

        private void WinLossAmt_LostFocus(object pData) {
            CompWinLossTranDtlResult = pData as GetCompWinLossTranDtl_ByCompWLTranRIDResult;
            if (CompWinLossTranDtlResult != null) {
                //_wSettleWinLossAmt = (decimal)(CompWinLossTranDtlResult.wWinLossAmt) * (CompWinLossTranDtlResult.wFxRate);
                CompWinLossTranDtlResult.wDisplaySumWinLossAmt = CompWinLossTranDtlResult.wWinLossAmt + CompWinLossTranDtlResult.wSumWinLossAmt;
                CompWinLossTranDtlResult.wSumAllAmt = CompWinLossTranDtlResult.wWinLossAmt + CompWinLossTranDtlResult.wBuyChipAmt + CompWinLossTranDtlResult.wCasinoWinLossAmt;
            }
        }

        private void BuyChipAmt_LostFocus(object pData) {
            CompWinLossTranDtlResult = pData as GetCompWinLossTranDtl_ByCompWLTranRIDResult;
            if (CompWinLossTranDtlResult != null) {
                //_wSettleWinLossAmt = (decimal)(CompWinLossTranDtlResult.wWinLossAmt) * (CompWinLossTranDtlResult.wFxRate);
                CompWinLossTranDtlResult.wDisplaySumBuyChipAmt = CompWinLossTranDtlResult.wBuyChipAmt + CompWinLossTranDtlResult.wSumBuyChipAmt;
                CompWinLossTranDtlResult.wSumAllAmt = CompWinLossTranDtlResult.wWinLossAmt + CompWinLossTranDtlResult.wBuyChipAmt + CompWinLossTranDtlResult.wCasinoWinLossAmt;
            }
        }

        private void CasinoWinLossAmt_LostFocus(object pData) {
            CompWinLossTranDtlResult = pData as GetCompWinLossTranDtl_ByCompWLTranRIDResult;
            if (CompWinLossTranDtlResult != null) {
                //_wSettleWinLossAmt = (decimal)(CompWinLossTranDtlResult.wWinLossAmt) * (CompWinLossTranDtlResult.wFxRate);
                CompWinLossTranDtlResult.wDisplaySumCasinoWinLossAmt = CompWinLossTranDtlResult.wCasinoWinLossAmt + CompWinLossTranDtlResult.wSumCasinoWinLossAmt;
                CompWinLossTranDtlResult.wSumAllAmt = CompWinLossTranDtlResult.wWinLossAmt + CompWinLossTranDtlResult.wBuyChipAmt + CompWinLossTranDtlResult.wCasinoWinLossAmt;
            }
        }

        //Command Function
        public override bool Before_SaveCommand() {
            //if (CompanyResult.wCompNo == null || string.IsNullOrEmpty(CompanyResult.wCName)) {
            //    ShowMessage(DialogType.Caution, Lang.global_msgMissData);
            //    return false;
            //}

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        #region Function
        private void LoadData() {
            //GetCompany_ByRowIDRp _u = await _repository.GetCompany_ByRowId((ParamIn == null) ? -1 : ParamIn.bRowID);
            //if (_u.msg == "OK") {
            //    CompanyResult = _u.wLst;
            //    LoadUsrSMSTel_Tel(CompanyResult.wCompNo);
            //    LoadUsrSMSTel_SMSStaff(CompanyResult.wCompNo);
            //    LoadUsrSMSTel_SMSStaffCage(CompanyResult.wCompNo);
            //    LoadUsrSMSTel_EnquiryTel(CompanyResult.wCompNo);
            //} else {
            //    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            //}
            LoadCompWinLossTranDtl();
        }

        private async void LoadCompWinLossTranDtl() {
            IsBusy = true;
            try {
                GetCompWinLossTranDtl_ByCompWLTranRIDRp _rpCompWinLossTranDtl = await _repository.GetCompWinLossTranDtl_ByCompWLTranRIDAsync(new GetCompWinLossTranDtl_ByCompWLTranRIDRt() {
                    pCompWLTranRowID = ((ParamIn == null) ? -1 : ParamIn.bRowID),
                    pCompNo = 0,
                    bCageCodeIn = "",
                    pDate = wDate,
                    pSpecialRole = Check_RoleFunction("UPDATE", "COMPWINLOSSTRANDTLSPL") ? 'Y' : 'N',
                    pIsTemplate = 'N'
                });
                if (_rpCompWinLossTranDtl.msg == "OK") {
                    CompWinLossTranDtl = new DataList<GetCompWinLossTranDtl_ByCompWLTranRIDResult>(_rpCompWinLossTranDtl.wLst);
                    if (_rpCompWinLossTranDtl.wLst.Any()) {
                        CompWinLossTranDtl_Display = new List<CompWinLossTranDtlModel>();
                        //foreach (var item in CompWinLossTranDtl) {
                        CompWinLossTranDtl_Display = CompWinLossTranDtl.Select(s => s.CastWithPropertyNames<CompWinLossTranDtlModel>()).ToList();

                        //}
                    } else
                        LoadPrevCompWinLossTranDtl();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rpCompWinLossTranDtl.msg);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            } finally {
                IsBusy = false;
            }
        }

        private async void LoadPrevCompWinLossTranDtl() {
            GetCompWinLossTranDtl_ByCompWLTranRIDRp _rpCompWinLossTranDtl = await _repository.GetCompWinLossTranDtl_ByCompWLTranRIDAsync(new GetCompWinLossTranDtl_ByCompWLTranRIDRt() {
                pCompWLTranRowID = ((ParamIn == null) ? -1 : ParamIn.bRowID),
                pCompNo = 0,
                bCageCodeIn = "",
                pDate = wDate.AddDays(-1),
                pSpecialRole = 'Y',
                pIsTemplate = 'Y'
            });
            if (_rpCompWinLossTranDtl.msg == "OK") {
                CompWinLossTranDtl = new DataList<GetCompWinLossTranDtl_ByCompWLTranRIDResult>(_rpCompWinLossTranDtl.wLst);
                CompWinLossTranDtl_Display = new List<CompWinLossTranDtlModel>();
                //foreach (var item in CompWinLossTranDtl) {
                CompWinLossTranDtl_Display = CompWinLossTranDtl.Select(s => s.CastWithPropertyNames<CompWinLossTranDtlModel>()).ToList();
                //}

            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rpCompWinLossTranDtl.msg);
            }
        }

        private async void SaveData() {
            //CompanyResult.wUpdBy = base.UpdateUserRid ?? 0;
            //string _wTel = "";
            //string _wSMSStaff = "";
            //string _wSMSStaffCage = "";

            IsBusy = true;
            try {
                List<GetCompWinLossTranDtl_ByCompWLTranRIDResult> tmpData = new List<GetCompWinLossTranDtl_ByCompWLTranRIDResult>();
                ////pRt.pData


                foreach (GetCompWinLossTranDtl_ByCompWLTranRIDResult model in CompWinLossTranDtl) {
                    if (model.RowID == 0) {
                        //tmpData.Add(new GetCompWinLossTranDtl_ByCompWLTranRIDResult() { RowID = 0, RecordState = "I" });
                        model.RowID = 0;
                        model.RecordState = "I";
                        tmpData.Add(model);
                    } else {
                        //tmpData.Add(new GetCompWinLossTranDtl_ByCompWLTranRIDResult() { RowID = model.RowID, RecordState = "U" });
                        model.RecordState = "U";
                        tmpData.Add(model);
                    }
                }
                foreach (var _dtl in DelCompWinLossTranDtlLst) {
                    _dtl.RecordState = "D";
                    tmpData.Add(_dtl);
                }

                var _IsValid = false;
                var _toDoDict = SeperateByCompNo(tmpData);
                foreach (var _compLst in _toDoDict) {
                    if (string.IsNullOrEmpty(_compLst.Key) || _compLst.Value.Where(m => string.IsNullOrEmpty(m.wCompName)).Any()) {
                        _IsValid = false;
                        ShowMessage(DialogType.Caution, Lang.global_msgCautionHeader + "\n" + String.Format("{0}", Lang.msgInfoInputMissing));
                        break;
                    }

                    _IsValid = ValidateCompWLTranDlt(_compLst.Value);

                    if (!_IsValid) {
                        ShowMessage(DialogType.Caution, Lang.global_msgCautionHeader + "\n" + String.Format("{0}同{1}同{2}" + Lang.global_msgCannotInputDuplicate,
                            Lang.global_txtCompWinLossComp, Lang.global_txtChip, Lang.global_txtCurrCode));
                        break;
                    }
                }

                if (_IsValid) {
                    int _successCount = 0;

                    foreach (var _cageLst in _toDoDict) {
                        SetCompWinLossTranDtlRt pRt = new SetCompWinLossTranDtlRt();
                        string _rtn = string.Empty;
                        string _cageCodeIn = _cageLst.Key;
                        long _compWLTranRowId = _cageLst.Value.FirstOrDefault(m => m.wCompWLTranRowID != 0) != null ? _cageLst.Value.FirstOrDefault(m => m.wCompWLTranRowID != 0).wCompWLTranRowID : 0;
                        var _data = _cageLst.Value.ToArray();
                        pRt.pLst = _data;
                        pRt.bMainCompNo = LoginInfo.wCompMainNo;
                        pRt.pCageCodeIn = _cageCodeIn;
                        pRt.pCompWLTranRowID = _compWLTranRowId;  //CompWinLossTranResult.RowID == null ? 0 : CompWinLossTranResult.RowID;
                        pRt.pCurrCode = "HKD";
                        pRt.pDate = wDate;
                        pRt.pUpdBy = base.UpdateUserRid ?? 0;
                        pRt.pSpecialRole = Check_RoleFunction("UPDATE", "COMPWINLOSSTRANDTLSPL") ? 'Y' : 'N';
                        _rtn = await _repository.SetCompWinLossTranDtlAsync(pRt);
                        if (_rtn == "OK") {
                            _successCount++;
                        } else {
                            var _errMsg = Lang.ResourceManager.GetString(_rtn) ?? _rtn;
                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _errMsg);
                        }
                    }

                    if (_successCount == _toDoDict.Count) {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        base.Run_CloseCommand();
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, _ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private Dictionary<string, List<GetCompWinLossTranDtl_ByCompWLTranRIDResult>> SeperateByCompNo(List<GetCompWinLossTranDtl_ByCompWLTranRIDResult> data) {
            var _resultDict = new Dictionary<string, List<GetCompWinLossTranDtl_ByCompWLTranRIDResult>>();

            foreach (var _tran in data) {
                string _cageCodeIn = _tran.wCageCodeIn;

                if (!_resultDict.ContainsKey(_cageCodeIn)) {
                    var _tmpList = new List<GetCompWinLossTranDtl_ByCompWLTranRIDResult>();
                    _tmpList.Add(_tran);
                    _resultDict.Add(_cageCodeIn, _tmpList);
                } else {
                    _resultDict.FirstOrDefault(m => m.Key == _cageCodeIn).Value.Add(_tran);
                }
            }

            return _resultDict;
        }

        private bool ValidateCompWLTranDlt(List<GetCompWinLossTranDtl_ByCompWLTranRIDResult> data) {
            var _tmp = data.Where(m => m.RecordState != "D");

            var _duplicateCount = _tmp.Select(d => new { d.wCompName, d.wChipType, d.wCurrCode }).Distinct().Count();

            return _tmp.Count() == _duplicateCount;
        }

        #endregion

    }
}