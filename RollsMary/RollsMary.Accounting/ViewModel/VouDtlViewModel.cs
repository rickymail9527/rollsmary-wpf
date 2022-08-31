using GalaSoft.MvvmLight.Command;
using Microsoft.Win32;
using RollsMary.Accounting.AccountingService;
using RollsMary.Accounting.Model;
using RollsMary.Accounting.Service;
using RollsMary.Base.BaseService;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.IO;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace RollsMary.Accounting.ViewModel {
    public class VouDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<VouDtlViewModel>(TypeKey);
        }

        #region private properties
        private IAccountingRepository _repository;
        #endregion

        #region Constructor
        public VouDtlViewModel(IAccountingRepository repository) {
            _repository = repository;
        }
        #endregion

        #region getters and setters
        private RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel _UcCompanyLocationVM;
        public RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel UcCompanyLocationVM {
            get {
                //Load when using control
                if (_UcCompanyLocationVM == null) {
                    _UcCompanyLocationVM = new RollsMary.Base.ViewModel.UserControls.UcCompanyViewModel();
                    _UcCompanyLocationVM.IsShowAllLocation = _UcCompanyLocationVM.IsShowComp = _UcCompanyLocationVM.IsShowCurrCode = _UcCompanyLocationVM.IsShowAllCompany = _UcCompanyLocationVM.IsShowCage = false;
                    _UcCompanyLocationVM.IsShowDropDownComp = true;
                    _UcCompanyLocationVM.IsShowLocation = true;
                    _UcCompanyLocationVM.wIsEnabled = false;
                    _UcCompanyLocationVM.wLocationText = Lang.txtArea;
                }
                return _UcCompanyLocationVM;
            }
        }

        private ObservableCollection<Option> _UcCompanyLst;
        public ObservableCollection<Option> UcCompanyLst {
            get {
                //Load when using control
                if (_UcCompanyLst == null && GlVou_ByRowIDResult != null) {
                    _UcCompanyLst = new ObservableCollection<Option>(SysInfo.UcCompany.Where(w => w.wLocationGrp == GlVou_ByRowIDResult.wLocationGrp || GlVou_ByRowIDResult.wLocationGrp == "")
                                                                                      .GroupBy(g => new { g.wCompNo, g.wCName })
                                                                                      .Select(x => new Option() {
                                                                                          Key = x.First().wCompNo.ToString(),
                                                                                          Title = x.First().wCName
                                                                                      }));
                    _UcCompanyLst.Insert(0, new Option() { Key = "0", Title = Lang.CompanyGroup });
                    SelectedCompany = _UcCompanyLst.FirstOrDefault();
                }
                return _UcCompanyLst;
            }
        }

        private ObservableCollection<GetNormalFxMasterResult> _FxMasterLstResult;
        public ObservableCollection<GetNormalFxMasterResult> FxMasterLstResult {
            get {
                return _FxMasterLstResult;
            }
            set {
                Set(() => FxMasterLstResult, ref _FxMasterLstResult, value);
            }
        }

        private GetNormalFxMasterResult _SelectedFxMasterResult;

        public GetNormalFxMasterResult SelectedFxMasterResult {
            get { return _SelectedFxMasterResult; }
            set {
                Set(() => SelectedFxMasterResult, ref _SelectedFxMasterResult, value);
            }
        }

        private ObservableCollection<GetCOAOptionsResult> _COAOptionLstResult;
        public ObservableCollection<GetCOAOptionsResult> COAOptionLstResult {
            get {
                return _COAOptionLstResult;
            }
            set {
                Set(() => COAOptionLstResult, ref _COAOptionLstResult, value);
            }
        }

        private ObservableCollection<GetCOAOptionsResult> _COAOptionLstForCOAResult;
        public ObservableCollection<GetCOAOptionsResult> COAOptionLstForCOAResult {
            get {
                return _COAOptionLstForCOAResult;
            }
            set {
                Set(() => COAOptionLstForCOAResult, ref _COAOptionLstForCOAResult, value);
            }
        }

        private GetCOAOptionsResult _SelectedCOAOptionResult;

        public GetCOAOptionsResult SelectedCOAOptionResult {
            get { return _SelectedCOAOptionResult; }
            set {
                Set(() => SelectedCOAOptionResult, ref _SelectedCOAOptionResult, value);
            }
        }

        private ObservableCollection<GetVouPrefixListResult> _VouPrefixLstResult;
        public ObservableCollection<GetVouPrefixListResult> VouPrefixLstResult {
            get {
                return _VouPrefixLstResult;
            }
            set {
                Set(() => VouPrefixLstResult, ref _VouPrefixLstResult, value);
            }
        }

        private GetVouPrefixListResult _SelectedPrefixResult;

        public GetVouPrefixListResult SelectedPrefixResult {
            get { return _SelectedPrefixResult; }
            set {
                Set(() => SelectedPrefixResult, ref _SelectedPrefixResult, value);
            }
        }

        private ObservableCollection<GetGlDeptListResult> _GlDeptLstResult;
        public ObservableCollection<GetGlDeptListResult> GlDeptLstResult {
            get {
                return _GlDeptLstResult;
            }
            set {
                Set(() => GlDeptLstResult, ref _GlDeptLstResult, value);
            }
        }

        private ObservableCollection<GetVouDtlResult> _VouDtlLstResult;
        public ObservableCollection<GetVouDtlResult> VouDtlLstResult {
            get {
                if (_VouDtlLstResult == null) {
                    _VouDtlLstResult = new ObservableCollection<GetVouDtlResult>();
                }
                return _VouDtlLstResult;
            }
            set {
                Set(() => VouDtlLstResult, ref _VouDtlLstResult, value);
            }
        }

        private GetVouDtlResult _SelectedVouDtlResult;
        public GetVouDtlResult SelectedVouDtlResult {
            get {
                return _SelectedVouDtlResult;
            }
            set {
                Set(() => SelectedVouDtlResult, ref _SelectedVouDtlResult, value);
            }
        }

        private List<GetVouDtlResult> _DeletedVouDtlResult;
        public List<GetVouDtlResult> DeletedVouDtlResult {
            get {
                return _DeletedVouDtlResult;
            }
            set {
                Set(() => DeletedVouDtlResult, ref _DeletedVouDtlResult, value);
            }
        }

        private GetGlVou_ByRowIDResult _GlVou_ByRowIDResult;
        public GetGlVou_ByRowIDResult GlVou_ByRowIDResult {
            get {
                return _GlVou_ByRowIDResult;
            }
            set {
                Set(() => GlVou_ByRowIDResult, ref _GlVou_ByRowIDResult, value);
            }
        }

        private List<GetLatestCurrentResult> _LatestCurrentResult;
        public List<GetLatestCurrentResult> LatestCurrentResult {
            get {
                return _LatestCurrentResult;
            }
            set {
                Set(() => LatestCurrentResult, ref _LatestCurrentResult, value);
            }
        }

        private ObservableCollection<SumValuesModel> _VoucherSumResult;
        public ObservableCollection<SumValuesModel> VoucherSumResult {
            get {
                return _VoucherSumResult;
            }
            set {
                Set(() => VoucherSumResult, ref _VoucherSumResult, value);
            }
        }

        private DateTime _VouDate;
        public DateTime VouDate {
            get {
                return _VouDate;
            }
            set {
                Set(() => VouDate, ref _VouDate, value);
            }
        }

        private string _Remark;
        public string Remark {
            get {
                return _Remark;
            }
            set {
                Set(() => Remark, ref _Remark, value);
            }
        }

        private bool _ReviewIsVisible;
        public bool ReviewIsVisible {
            get {
                return _ReviewIsVisible;
            }
            set {
                Set(() => ReviewIsVisible, ref _ReviewIsVisible, value);
            }
        }

        private bool _AlreadyReviewIsVisible;
        public bool AlreadyReviewIsVisible {
            get {
                return _AlreadyReviewIsVisible;
            }
            set {
                Set(() => AlreadyReviewIsVisible, ref _AlreadyReviewIsVisible, value);
            }
        }

        private bool _VouPrefixIsEnabled;
        public bool VouPrefixIsEnabled {
            get {
                return _VouPrefixIsEnabled;
            }
            set {
                Set(() => VouPrefixIsEnabled, ref _VouPrefixIsEnabled, value);
            }
        }

        private bool _BtnEditIsVisible;
        public bool BtnEditIsVisible {
            get {
                return _BtnEditIsVisible;
            }
            set {
                Set(() => BtnEditIsVisible, ref _BtnEditIsVisible, value);
            }
        }

        private Option _SelectedCompany;
        public Option SelectedCompany {
            get {
                return _SelectedCompany;
            }
            set {
                Set(() => SelectedCompany, ref _SelectedCompany, value);
            }
        }

        private string _TotalAmtStr;
        public string TotalAmtStr {
            get {
                return _TotalAmtStr;
            }
            set {
                Set(() => TotalAmtStr, ref _TotalAmtStr, value);
            }
        }

        private int _CompRecordValue;
        public int CompRecordValue {
            get {
                return _CompRecordValue;
            }
            set {
                Set(() => CompRecordValue, ref _CompRecordValue, value);
            }
        }

        private int _COARecordValue;
        public int COARecordValue {
            get {
                return _COARecordValue;
            }
            set {
                Set(() => COARecordValue, ref _COARecordValue, value);
            }
        }

        private decimal totalCreditAmt = 0;
        private decimal totalDebitAmt = 0;

        volatile bool isLoadingRow = false;
        volatile bool isAutoGenProcessing = false;

        private List<GetGlVouImageListResult> GlVouImageListResult;

        private SolidColorBrush _ColorBrushAutoGen = new SolidColorBrush(Color.FromArgb(255, 253, 215, 00));
        public SolidColorBrush ColorBrushAutoGen {
            get {
                return _ColorBrushAutoGen;
            }
            set {
                Set(() => ColorBrushAutoGen, ref _ColorBrushAutoGen, value);
            }
        }

        private byte[] _wVouImage;
        public byte[] wVouImage {
            get {
                return _wVouImage;
            }
            set {
                Set(() => wVouImage, ref _wVouImage, value);
            }
        }

        #endregion

        #region Command
        private ICommand _EditCommand;
        public ICommand EditCommand {
            get {
                if (_EditCommand == null) {
                    _EditCommand = new RelayCommand<object>((param) => OnEditData(param));
                }
                return _EditCommand;
            }
        }

        private ICommand _UploadCommand;
        public ICommand UploadCommand {
            get {
                if (_UploadCommand == null) {
                    _UploadCommand = new RelayCommand<object>((param) => OnUploadData(param));
                }
                return _UploadCommand;
            }
        }

        private ICommand _EditPhotoCommand;
        public ICommand EditPhotoCommand {
            get {
                if (_EditPhotoCommand == null) {
                    _EditPhotoCommand = new RelayCommand<object>((param) => OnEditPhotoData(param));
                }
                return _EditPhotoCommand;
            }
        }

        private ICommand _UploadPhotoCommand;
        public ICommand UploadPhotoCommand {
            get {
                if (_UploadPhotoCommand == null) {
                    _UploadPhotoCommand = new RelayCommand(() => OnUploadPhotoData());
                }
                return _UploadPhotoCommand;
            }
        }

        private ICommand _AutoGenCommand;
        public ICommand AutoGenCommand {
            get {
                if (_AutoGenCommand == null) {
                    _AutoGenCommand = new RelayCommand(() => OnAutoGenData());
                }
                return _AutoGenCommand;
            }
        }

        private ICommand _DeleteVoucherCommand;
        public ICommand DeleteVoucherCommand {
            get {
                if (_DeleteVoucherCommand == null) {
                    _DeleteVoucherCommand = new RelayCommand(() => OnDeleteVoucherData());
                }
                return _DeleteVoucherCommand;
            }
        }

        private ICommand _ReviewCommand;
        public ICommand ReviewCommand {
            get {
                if (_ReviewCommand == null) {
                    _ReviewCommand = new RelayCommand<object>((param) => OnReviewData(param));
                }
                return _ReviewCommand;
            }
        }

        private ICommand _CompSelectionChangedCommand;
        public ICommand CompSelectionChangedCommand {
            get {
                if (_CompSelectionChangedCommand == null) {
                    _CompSelectionChangedCommand = new RelayCommand<object>((param) => OnCompSelectionChangedData(param));
                }
                return _CompSelectionChangedCommand;
            }
        }

        private ICommand _DeptCodeSelectionChangedCommand;
        public ICommand DeptCodeSelectionChangedCommand {
            get {
                if (_DeptCodeSelectionChangedCommand == null) {
                    _DeptCodeSelectionChangedCommand = new RelayCommand<object>((param) => OnDeptCodeSelectionChangedData(param));
                }
                return _DeptCodeSelectionChangedCommand;
            }
        }

        private ICommand _CurrCodeSelectionChangedCommand;
        public ICommand CurrCodeSelectionChangedCommand {
            get {
                if (_CurrCodeSelectionChangedCommand == null) {
                    _CurrCodeSelectionChangedCommand = new RelayCommand<object>((param) => OnCurrCodeSelectionChangedData(param));
                }
                return _CurrCodeSelectionChangedCommand;
            }
        }

        private ICommand _CreditAmtValueChangedCommand;
        public ICommand CreditAmtValueChangedCommand {
            get {
                if (_CreditAmtValueChangedCommand == null) {
                    _CreditAmtValueChangedCommand = new RelayCommand<object>((param) => OnCreditAmtValueChangedData(param));
                }
                return _CreditAmtValueChangedCommand;
            }
        }

        private ICommand _DebitAmtValueChangedCommand;
        public ICommand DebitAmtValueChangedCommand {
            get {
                if (_DebitAmtValueChangedCommand == null) {
                    _DebitAmtValueChangedCommand = new RelayCommand<object>((param) => OnDebitAmtValueChangedData(param));
                }
                return _DebitAmtValueChangedCommand;
            }
        }

        private ICommand _CurrRateValueChangedCommand;
        public ICommand CurrRateValueChangedCommand {
            get {
                if (_CurrRateValueChangedCommand == null) {
                    _CurrRateValueChangedCommand = new RelayCommand<object>((param) => OnCurrRateValueChangedData(param));
                }
                return _CurrRateValueChangedCommand;
            }
        }

        private ICommand _CurrCodeMouseUpCommand;
        public ICommand CurrCodeMouseUpCommand {
            get {
                if (_CurrCodeMouseUpCommand == null) {
                    _CurrCodeMouseUpCommand = new RelayCommand<object>((param) => OnCurrCodeMouseUpData(param));
                }
                return _CurrCodeMouseUpCommand;
            }
        }

        private ICommand _LvMouseLeftButtonDownCommand;
        public ICommand LvMouseLeftButtonDownCommand {
            get {
                if (_LvMouseLeftButtonDownCommand == null) {
                    _LvMouseLeftButtonDownCommand = new RelayCommand<object>((param) => OnLvMouseLeftButtonDownData(param));
                }
                return _LvMouseLeftButtonDownCommand;
            }
        }
        #endregion

        #region public funciton
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.VOUDTL;
            ModuleTitle = Lang.typeVOUDTL_Core;
            SetDtlTitleName(Lang.typeVOUDTL_Core);
            base.Set_ViewModel();
        }

        public override void Preload() {
            //LoadFxMasterData();
            //LoadCOAOptionsData();
            //LoadVouPrefixData();
            //LoadGlDeptData();
            LoadData();
            base.Preload();
        }

        public override void Run_AddCommand() {
            PreGenerateNewRecord();
            base.Run_AddCommand();
        }

        public override void Run_ResetCommand() {
            ResetData();
            base.Run_ResetCommand();
        }

        public override void Run_DelCommand() {
            DeleteData();
            base.Run_ResetCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override bool Before_SaveCommand() {
            //List<GetVouDtlResult> _vouLst = VouDtlLstResult.Where(w => w.wVouAmtMain <= 0 || w.wVouAmtMain == null).ToList();
            //if ((!IsRollexImport()) && _vouLst.Count > 0) {
            //    VouDtlLstResult.Remove(_vouLst.Last());
            //}

            //CheckDebitCreditSumResultType _rslt = ReloadAndCheckSumDataGrid();
            //if (_rslt == CheckDebitCreditSumResultType.MoreThanOneCurrency) {
            //    ShowMessage(DialogType.Information, Lang.global_msgMoreThanOneCurrency + "\n");
            //    PreGenerateNewRecord();
            //    return false;
            //} else if (_rslt == CheckDebitCreditSumResultType.NotBalancedWithBothSideInput) {
            //    ShowMessage(DialogType.Information, Lang.global_msgDebitCreditMistmatch + "\n");
            //    PreGenerateNewRecord();
            //    return false;
            //} else if (_rslt == CheckDebitCreditSumResultType.BothZero) {
            //    ShowMessage(DialogType.Information, Lang.global_msgBothCreditDebitZeroh + "\n");
            //    PreGenerateNewRecord();
            //    return false;
            //} else if (_rslt == CheckDebitCreditSumResultType.NotBalancedWithOneSideInput) {
            //    if (IsRollexImport()) {
            //        ShowMessage(DialogType.Information, Lang.global_msgDebitCreditMistmatchRollexImport + "\n");
            //    } else {
            //        GetVouDtlResult _vd = new GetVouDtlResult();
            //        _vd.wCurrCode = "HKD";
            //        _vd.wCurrRate = 1;
            //        _vd.wBalType = (totalCreditAmt == 0) ? 'C' : (totalDebitAmt == 0) ? 'D' : ' ';

            //        //Popup ActionVouDtl
            //        return false;
            //    }
            //}

            //SaveData();

            return base.Before_SaveCommand();
        }

        #endregion

        #region private function
        private void LoadFxMasterData() {
            LoadLatestCurrentData();
            GetNormalFxMasterRp _u = _repository.GetNormalFxMaster();
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    List<string> _currCodeLst = new List<string>();
                    _currCodeLst.Add("HKD");
                    _currCodeLst.Add("MOP");
                    _currCodeLst.Add("PHP");
                    _currCodeLst.Add("WON");
                    _currCodeLst.Add("AUD");
                    _currCodeLst.Add("RMB");
                    _currCodeLst.Add("VND");
                    _currCodeLst.Add("USD");
                    _currCodeLst.Add("UST");

                    FxMasterLstResult = new ObservableCollection<GetNormalFxMasterResult>(_u.wLst.Where(x => !(x.wCurrCode.Contains("MAIN")) && _currCodeLst.Contains(x.wCurrCode)));
                    SelectedFxMasterResult = FxMasterLstResult.FirstOrDefault();//先獲取第一項，再排序
                    FxMasterLstResult = new ObservableCollection<GetNormalFxMasterResult>(FxMasterLstResult.OrderBy(w => w.wCurrCode));
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
        }

        private void LoadCOAOptionsData() {
            string _yearMt = "";
            _yearMt = GlVou_ByRowIDResult.wVouDate == null ? "" : ((DateTime)GlVou_ByRowIDResult.wVouDate).ToString(ConstantString.STR_DATE_YEARMTH);

            GetCOAOptionsRt _rt = new GetCOAOptionsRt() { pYearMth = _yearMt };
            GetCOAOptionsRp _u = _repository.GetSyncCOAOptions(_rt);
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    COAOptionLstResult = new ObservableCollection<GetCOAOptionsResult>(_u.wLst.OrderBy(o => o.wAcctNo));
                    COAOptionLstForCOAResult = new ObservableCollection<GetCOAOptionsResult>(COAOptionLstResult.Where(w => w.wAcctGrp == "5").OrderBy(o => o.wAcctNo));
                    SelectedCOAOptionResult = COAOptionLstForCOAResult.FirstOrDefault();
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
        }

        private void LoadVouPrefixData() {
            GetVouPrefixListRp _u = _repository.GetSyncVouPrefixList();
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    VouPrefixLstResult = new ObservableCollection<GetVouPrefixListResult>(_u.wLst);
                    SelectedPrefixResult = VouPrefixLstResult.Where(x => x.wVouPrefix == GlVou_ByRowIDResult.wVouPrefix).FirstOrDefault();
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
        }

        private void LoadGlDeptData() {
            GetGlDeptListRt _rt = new GetGlDeptListRt();
            GetGlDeptListRp _u = _repository.GetSyncGlDeptList(_rt);
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    GlDeptLstResult = new ObservableCollection<GetGlDeptListResult>(_u.wLst);
                    GlDeptLstResult.Insert(0, new GetGlDeptListResult() { wDeptCode = "", wDeptName = "" });
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
        }

        private async void LoadLatestCurrentData() {
            GetLatestCurrentRt _rt = new GetLatestCurrentRt();
            _rt.pYearMth = (DateTime.Now.Year + DateTime.Now.Month).ToString();
            GetLatestCurrentRp _u = await _repository.GetLatestCurrent(_rt);
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    LatestCurrentResult = _u.wLst.ToList();
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
            if (IsRollexImport()) {
                if (ParamIn != null && ((EditGlVouMessage)ParamIn).AccountingSummaryValuesResult is ObservableCollection<GetAccountingSummaryValuesResult>) {
                    ObservableCollection<GetAccountingSummaryValuesResult> _rslt = ((EditGlVouMessage)ParamIn).AccountingSummaryValuesResult as ObservableCollection<GetAccountingSummaryValuesResult>;
                    if (_rslt.Count > 0) {
                        GetAccountingSummaryValuesResult _r = _rslt.First();

                        //股本
                        GetVouDtlResult _gvdNew = new GetVouDtlResult {
                            wCompNo = 0,
                            wCompName = Lang.CompanyGroup,
                            wDeptCode = null,
                            wAcctCode = "R CAPITAL",
                            wShare = new byte(),
                            wRefNo = "",
                            wVouDesc = Lang.global_txtIOUTran_SO,
                            wEventCode = "",
                            wBalType = 'C',
                            wVouAmt = Math.Round((decimal)_r.wCapitalAmtTotal),
                            wCurrCode = "HKD",
                            wCurrRate = 1,
                            wVouAmtMain = Math.Round((decimal)_r.wCapitalAmtTotal),
                            wIsAutoGen = "N",
                            wUpdDt = DateTime.UtcNow.AddHours(8),
                            wRecordState = 0
                        };

                        VouDtlLstResult.Add(_gvdNew);

                        //月息
                        _gvdNew = new GetVouDtlResult {
                            wCompNo = 0,
                            wCompName = Lang.CompanyGroup,
                            wDeptCode = null,
                            wAcctCode = "R MTH INT",
                            wShare = new byte(),
                            wRefNo = "",
                            wVouDesc = Lang.global_txtCapitalTranM,
                            wEventCode = "",
                            wBalType = 'C',
                            wVouAmt = Math.Round((decimal)_r.wMthInterestAmtTotal),
                            wCurrCode = "HKD",
                            wCurrRate = 1,
                            wVouAmtMain = Math.Round((decimal)_r.wMthInterestAmtTotal),
                            wIsAutoGen = "N",
                            wUpdDt = DateTime.UtcNow.AddHours(8),
                            wRecordState = 0
                        };

                        VouDtlLstResult.Add(_gvdNew);

                        //賭場CREDIT
                        _gvdNew = new GetVouDtlResult {
                            wCompNo = 0,
                            wCompName = Lang.CompanyGroup,
                            wDeptCode = null,
                            wAcctCode = "R CAS CRED",
                            wShare = new byte(),
                            wRefNo = "",
                            wVouDesc = Lang.txtCasinoCredit,
                            wEventCode = "",
                            wBalType = 'C',
                            wVouAmt = Math.Round((decimal)_r.wMasterCasinoCreditAmtTotal),
                            wCurrCode = "HKD",
                            wCurrRate = 1,
                            wVouAmtMain = Math.Round((decimal)_r.wMasterCasinoCreditAmtTotal),
                            wIsAutoGen = "N",
                            wUpdDt = DateTime.UtcNow.AddHours(8),
                            wRecordState = 0
                        };

                        VouDtlLstResult.Add(_gvdNew);

                        //貸款
                        _gvdNew = new GetVouDtlResult {
                            wCompNo = 0,
                            wCompName = Lang.CompanyGroup,
                            wDeptCode = null,
                            wAcctCode = "R MARKER",
                            wShare = new byte(),
                            wRefNo = "",
                            wVouDesc = Lang.GrpMarker,
                            wEventCode = "",
                            wBalType = 'D',
                            wVouAmt = Math.Round((decimal)_r.wMarkerTotal),
                            wCurrCode = "HKD",
                            wCurrRate = 1,
                            wVouAmtMain = Math.Round((decimal)_r.wMarkerTotal),
                            wIsAutoGen = "N",
                            wUpdDt = DateTime.UtcNow.AddHours(8),
                            wRecordState = 0
                        };

                        VouDtlLstResult.Add(_gvdNew);

                        //大薄(客戶)
                        _gvdNew = new GetVouDtlResult {
                            wCompNo = 0,
                            wCompName = Lang.CompanyGroup,
                            wDeptCode = null,
                            wAcctCode = "R CHIPB",
                            wShare = new byte(),
                            wRefNo = "",
                            wVouDesc = Lang.txtAuStoreBookCustomer,
                            wEventCode = "",
                            wBalType = 'C',
                            wVouAmt = Math.Round((decimal)_r.wChipTranBTotal_Agent),
                            wCurrCode = "HKD",
                            wCurrRate = 1,
                            wVouAmtMain = Math.Round((decimal)_r.wChipTranBTotal_Agent),
                            wIsAutoGen = "N",
                            wUpdDt = DateTime.UtcNow.AddHours(8),
                            wRecordState = 0
                        };

                        VouDtlLstResult.Add(_gvdNew);

                        //大薄(内部)
                        _gvdNew = new GetVouDtlResult {
                            wCompNo = 0,
                            wCompName = Lang.CompanyGroup,
                            wDeptCode = null,
                            wAcctCode = "R CHIPB S",
                            wShare = new byte(),
                            wRefNo = "",
                            wVouDesc = Lang.txtAuStoreBookStore,
                            wEventCode = "",
                            wBalType = 'C',
                            wVouAmt = Math.Round((decimal)_r.wChipTranBTotal_Internal),
                            wCurrCode = "HKD",
                            wCurrRate = 1,
                            wVouAmtMain = Math.Round((decimal)_r.wChipTranBTotal_Internal),
                            wIsAutoGen = "N",
                            wUpdDt = DateTime.UtcNow.AddHours(8),
                            wRecordState = 0
                        };

                        VouDtlLstResult.Add(_gvdNew);

                        //存款
                        _gvdNew = new GetVouDtlResult {
                            wCompNo = 0,
                            wCompName = Lang.CompanyGroup,
                            wDeptCode = null,
                            wAcctCode = "R CHIP",
                            wShare = new byte(),
                            wRefNo = "",
                            wVouDesc = Lang.global_txtTran,
                            wEventCode = "",
                            wBalType = 'C',
                            wVouAmt = Math.Round((decimal)_r.wChipTranTotal),
                            wCurrCode = "HKD",
                            wCurrRate = 1,
                            wVouAmtMain = Math.Round((decimal)_r.wChipTranTotal),
                            wIsAutoGen = "N",
                            wUpdDt = DateTime.UtcNow.AddHours(8),
                            wRecordState = 0
                        };

                        VouDtlLstResult.Add(_gvdNew);

                        //現金
                        _gvdNew = new GetVouDtlResult {
                            wCompNo = 0,
                            wCompName = Lang.CompanyGroup,
                            wDeptCode = null,
                            wAcctCode = "R CASH",
                            wShare = new byte(),
                            wRefNo = "",
                            wVouDesc = Lang.CashTypeCH,
                            wEventCode = "",
                            wBalType = 'D',
                            wVouAmt = Math.Round((decimal)_r.wCashTotal),
                            wCurrCode = "HKD",
                            wCurrRate = 1,
                            wVouAmtMain = Math.Round((decimal)_r.wCashTotal),
                            wIsAutoGen = "N",
                            wUpdDt = DateTime.UtcNow.AddHours(8),
                            wRecordState = 0
                        };

                        VouDtlLstResult.Add(_gvdNew);

                        //現金碼
                        _gvdNew = new GetVouDtlResult {
                            wCompNo = 0,
                            wCompName = Lang.CompanyGroup,
                            wDeptCode = null,
                            wAcctCode = "R CCHIP",
                            wShare = new byte(),
                            wRefNo = "",
                            wVouDesc = Lang.txtCashTypeCC,
                            wEventCode = "",
                            wBalType = 'D',
                            wVouAmt = Math.Round((decimal)_r.wCChipTotal),
                            wCurrCode = "HKD",
                            wCurrRate = 1,
                            wVouAmtMain = Math.Round((decimal)_r.wCChipTotal),
                            wIsAutoGen = "N",
                            wUpdDt = DateTime.UtcNow.AddHours(8),
                            wRecordState = 0
                        };

                        VouDtlLstResult.Add(_gvdNew);

                        //泥碼
                        _gvdNew = new GetVouDtlResult {
                            wCompNo = 0,
                            wCompName = Lang.CompanyGroup,
                            wDeptCode = null,
                            wAcctCode = "R NNCHIP",
                            wShare = new byte(),
                            wRefNo = "",
                            wVouDesc = Lang.txtNNChip,
                            wEventCode = "",
                            wBalType = 'D',
                            wVouAmt = Math.Round((decimal)_r.wNNChip_CurTotal),
                            wCurrCode = "HKD",
                            wCurrRate = 1,
                            wVouAmtMain = Math.Round((decimal)_r.wNNChip_CurTotal),
                            wIsAutoGen = "N",
                            wUpdDt = DateTime.UtcNow.AddHours(8),
                            wRecordState = 0
                        };

                        VouDtlLstResult.Add(_gvdNew);

                        //外館碼
                        _gvdNew = new GetVouDtlResult {
                            wCompNo = 0,
                            wCompName = Lang.CompanyGroup,
                            wDeptCode = null,
                            wAcctCode = "R FORE",
                            wShare = new byte(),
                            wRefNo = "",
                            wVouDesc = Lang.txtNNChipForeign,
                            wEventCode = "",
                            wBalType = 'D',
                            wVouAmt = Math.Round((decimal)_r.wNNChipForeignAmt),
                            wCurrCode = "HKD",
                            wCurrRate = 1,
                            wVouAmtMain = Math.Round((decimal)_r.wNNChipForeignAmt),
                            wIsAutoGen = "N",
                            wUpdDt = DateTime.UtcNow.AddHours(8),
                            wRecordState = 0
                        };

                        VouDtlLstResult.Add(_gvdNew);

                        //本票
                        _gvdNew = new GetVouDtlResult {
                            wCompNo = 0,
                            wCompName = Lang.CompanyGroup,
                            wDeptCode = null,
                            wAcctCode = "R P NOTE",
                            wShare = new byte(),
                            wRefNo = "",
                            wVouDesc = Lang.wPromissoryNote,
                            wEventCode = "",
                            wBalType = 'D',
                            wVouAmt = Math.Round((decimal)_r.wPromissoryNoteAmt),
                            wCurrCode = "HKD",
                            wCurrRate = 1,
                            wVouAmtMain = Math.Round((decimal)_r.wPromissoryNoteAmt),
                            wIsAutoGen = "N",
                            wUpdDt = DateTime.UtcNow.AddHours(8),
                            wRecordState = 0
                        };

                        VouDtlLstResult.Add(_gvdNew);

                        //掛數
                        _gvdNew = new GetVouDtlResult {
                            wCompNo = 0,
                            wCompName = Lang.CompanyGroup,
                            wDeptCode = null,
                            wAcctCode = "R B T SET",
                            wShare = new byte(),
                            wRefNo = "",
                            wVouDesc = Lang.txtBalanceToBe,
                            wEventCode = "",
                            wBalType = (_r.wBalToBeSettledAmt >= 0) ? 'D' : 'C',
                            wVouAmt = Math.Round((decimal)_r.wBalToBeSettledAmt),
                            wCurrCode = "HKD",
                            wCurrRate = 1,
                            wVouAmtMain = Math.Round((decimal)_r.wBalToBeSettledAmt),
                            wIsAutoGen = "N",
                            wUpdDt = DateTime.UtcNow.AddHours(8),
                            wRecordState = 0
                        };

                        VouDtlLstResult.Add(_gvdNew);

                        foreach (GetVouDtlResult _result in VouDtlLstResult) {
                            SetCurrRateIsEnabled(_result);
                            _result.PropertyChanged += VouDtl_PropertyChanged;
                        }

                        ReloadAndCheckSumDataGrid();
                    }
                }
            } else {
                LoadVouDtlData();
            }
        }

        private void VouDtl_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            switch (e.PropertyName) {
                case "wCurrRate":
                    if (sender is GetVouDtlResult) {
                        GetVouDtlResult _result = sender as GetVouDtlResult;
                        _result.wVouAmtMain = Math.Round((_result.wVouAmt ?? 0) / ((_result.wCurrRate == null || _result.wCurrRate == 0) ? 1 : (decimal)_result.wCurrRate), 0);
                    }
                    break;
            }
        }

        private async void LoadGlVouImage(int pVouId, int pVouDtlId) {
            //這裡是編輯圖片的時候要彈窗，現在不確定是寫到彈窗還是寫在這裡，sp:GetGlVouImageList
            GetGlVouImageListRt _rt = new GetGlVouImageListRt();
            _rt.pVouId = pVouId;
            _rt.pVouDtlId = pVouDtlId;
            GetGlVouImageListRp _u = await _repository.GetGlVouImageList(_rt);
            if (_u.msg == "OK") {
                if (_u.wLst != null && _u.wLst.Count() > 0) {
                    CreatePopup(typeof(View.Popup.ActionVouImageView),
                    "",
                    new ModelBase { bData = _u.wLst.ToList(), bActionType = ActionType.EDIT },
                    true);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + _u.msg);
            }
        }

        private async void LoadVouDtlData() {
            try {
                IsBusy = true;
                isLoadingRow = true;
                DeletedVouDtlResult = new List<GetVouDtlResult>();
                GetVouDtlRt _rt = new GetVouDtlRt();
                _rt.pVouId = GlVou_ByRowIDResult.wVouId;
                GetVouDtlRp _u = await _repository.GetVouDtl(_rt);
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        VouDtlLstResult = new ObservableCollection<GetVouDtlResult>(_u.wLst);
                        foreach (GetVouDtlResult _result in VouDtlLstResult) {
                            _result.wCurrCode = _result.wCurrCode == null ? SelectedFxMasterResult.wCurrCode : _result.wCurrCode;
                            SetCurrRateIsEnabled(_result);
                            _result.wRecordState = 1;

                            _result.PropertyChanged += VouDtl_PropertyChanged;
                        }
                    } else {
                        if (VouDtlLstResult != null) {
                            VouDtlLstResult.Clear();
                        }
                        if (!(ParamIn != null && ParamIn.bActionType == ActionType.INSERT)) {
                            ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                        }
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + _u.msg);
                }
                isLoadingRow = false;
                PreGenerateNewRecord();
                ReloadAndCheckSumDataGrid();

            } catch (Exception) {

                throw;

            } finally {
                IsBusy = false;
            }
        }

        private async void LoadData() {
            //IsBusy = true;
            if (ParamIn != null && ParamIn.bData is GetVouListResult) {
                GetVouListResult _result = ParamIn.bData as GetVouListResult;
                if (_result.wVouDate != null) {
                    VouDate = ((DateTime)_result.wVouDate).Date;
                } else {
                    VouDate = DateTime.UtcNow.AddHours(8).Date;
                }

                Remark = _result.wRemark;

                if (ParamIn.bActionType == ActionType.INSERT) {
                    GlVou_ByRowIDResult = new GetGlVou_ByRowIDResult() {
                        RowID = -1,
                        wVouDate = _result.wVouDate ?? DateTime.UtcNow.AddHours(8).Date,
                        wLocationGrp = _result.wLocationGrp
                    };
                    ReviewIsVisible = false;
                    AlreadyReviewIsVisible = false;
                }

                VouPrefixIsEnabled = (ParamIn.bActionType == ActionType.INSERT);
                BtnEditIsVisible = (ParamIn.bActionType == ActionType.EDIT) ? true : false;
            } else {
                VouDate = DateTime.UtcNow.AddHours(8).Date;
                Remark = string.Empty;
            }

            if (ParamIn != null && ParamIn.bActionType != ActionType.INSERT) {
                GetByRowIdRt _rt = new GetByRowIdRt() { RowID = (ParamIn == null) ? -1 : ((ModelBase)ParamIn).bRowID };
                GetGlVou_ByRowIDRp _c = await _repository.GetGlVou_ByRowID(_rt);
                if (_c.msg == "OK") {
                    GlVou_ByRowIDResult = _c.wLst;
                    ReviewIsVisible = GlVou_ByRowIDResult.wIsReviewed == "Y" ? false : true;
                    AlreadyReviewIsVisible = GlVou_ByRowIDResult.wIsReviewed == "Y" ? true : false;
                    Remark = GlVou_ByRowIDResult.wRemark;

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
                }
            }

            //if (GlVou_ByRowIDResult != null)
            //    UcCompanyLocationVM.SelectedLocation = UcCompanyLocationVM.LocationResult.Where(s => s.wLocationGrp == GlVou_ByRowIDResult.wLocationGrp).FirstOrDefault();

            LoadFxMasterData();
            LoadCOAOptionsData();
            LoadVouPrefixData();
            LoadGlDeptData();
            RaisePropertyChanged("UcCompanyLst");
            //LoadVouDtlData();
            //IsBusy = false;
            if (GlVou_ByRowIDResult != null) {
                //UcCompanyLocationVM.wLocation = GlVou_ByRowIDResult.wLocationGrp ?? "";
                UcCompanyLocationVM.SelectedLocation = UcCompanyLocationVM.LocationResult.Where(s => s.wLocationGrp == GlVou_ByRowIDResult.wLocationGrp).FirstOrDefault();
            }
        }

        private void PreGenerateNewRecord() {
            if (IsPassiveUIEvent())
                return;

            GetUniqueIDRt _rt = new GetUniqueIDRt();
            _rt.pCompNo = 0;
            _rt.pTableName = "GlVouDtl";
            _rt.pNoOfRecord = 1;
            GetUniqueIDRp _u = _repository.GetUniqueID(_rt);
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0) {
                    GetVouDtlResult _newResult = null;
                    if (VouDtlLstResult.Count == 0) {
                        _newResult = new GetVouDtlResult() { wVouId = GlVou_ByRowIDResult.wVouId, wUpdDt = DateTime.UtcNow.AddHours(8), wVouDtlId = Convert.ToInt32(_u.wLst.First().wUniqueID), wDeptCode = "", wCurrRate = 0, wVouAmtMain = null, wRecordState = 0 };
                        _newResult.PropertyChanged += VouDtl_PropertyChanged;
                        SetCurrRateIsEnabled(_newResult);
                        VouDtlLstResult.Add(_newResult);

                        SelectedVouDtlResult = _newResult;//默认选择最后一个
                    } else {
                        GetVouDtlResult _last = VouDtlLstResult.Last();
                        if ((_last.wVouAmtMain ?? 0) > 0) {
                            _newResult = new GetVouDtlResult() { wVouId = GlVou_ByRowIDResult.wVouId, wUpdDt = DateTime.UtcNow.AddHours(8), wVouDtlId = Convert.ToInt32(_u.wLst.First().wUniqueID), wCurrCode = _last.wCurrCode, wDeptCode = "", wRecordState = 0 };
                            _newResult.PropertyChanged += VouDtl_PropertyChanged;
                            _newResult.wCurrRate = _last.wCurrRate;//為了及時改變wVouAmtMain,所以要在PropertyChanged後面賦值
                            SetCurrRateIsEnabled(_newResult);
                            VouDtlLstResult.Add(_newResult);

                            SelectedVouDtlResult = _newResult;//默认选择最后一个
                        } else {
                            SelectedVouDtlResult = _last;//默认选择最后一个
                        }
                    }
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }
        }

        private void OnEditData(object param) {
            if (param != null && param is GetVouDtlResult) {
                GetVouDtlResult _result = param as GetVouDtlResult;
                LoadGlVouImage(-1, _result.wVouDtlId);
            }
        }

        private async void OnUploadData(object param) {
            if (param != null && param is GetVouDtlResult) {
                GetVouDtlResult _result = param as GetVouDtlResult;
                OpenFileDialog _fileDialog = new OpenFileDialog();
                _fileDialog.Multiselect = true;
                _fileDialog.Filter = "Image files (*.jpg)|*.jpg";
                var ret = _fileDialog.ShowDialog();
                List<GetGlVouImageListResult> _glVouImageListResult = new List<GetGlVouImageListResult>();
                if (ret != null && ret.Value) {
                    List<GetGlVouImageListResult> _gviLst = new List<GetGlVouImageListResult>();
                    foreach (Stream _fi in _fileDialog.OpenFiles()) {
                        var wPhoto = new BitmapImage();
                        wPhoto.BeginInit();
                        wPhoto.StreamSource = _fi;
                        wPhoto.EndInit();

                        int _longSide = Math.Max(wPhoto.PixelHeight, wPhoto.PixelWidth);
                        double _ratio = (_longSide >= ConstantString.IMAGERESOLUTION) ? (ConstantString.IMAGERESOLUTION / _longSide) : 1;
                        wPhoto.DecodePixelHeight = (int)(wPhoto.PixelHeight * _ratio);
                        wPhoto.DecodePixelWidth = (int)(wPhoto.PixelWidth * _ratio);
                        byte[] data;
                        JpegBitmapEncoder encoder = new JpegBitmapEncoder();
                        encoder.Frames.Add(BitmapFrame.Create(wPhoto));
                        using (MemoryStream ms = new MemoryStream()) {
                            encoder.Save(ms);
                            data = ms.ToArray();
                        }
                        _glVouImageListResult.Add(new GetGlVouImageListResult { wData = (data == null) ? null : Convert.ToBase64String(data), wVouDtlId = _result.wVouDtlId });
                    }

                    IsBusy = true;
                    try {
                        SetGlVouImageRt _rt = new SetGlVouImageRt {
                            bActionType = 'I',
                            bMainCompNo = LoginInfo.wCompNo,
                            wLst = _glVouImageListResult.ToArray(),
                        };
                        OnlyMsgRp _rp = await _repository.SetGlVouImage(_rt);
                        if (_rp.msg == "OK") {
                            ShowMessage(DialogType.Information, Lang.global_msgPhotoUploaded);
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgError + _rp.msg);
                        }
                    } finally {
                        IsBusy = false;
                    }

                }
            }
        }

        private void OnEditPhotoData(object param) {
            LoadGlVouImage(GlVou_ByRowIDResult.wVouId, -1);
        }

        private void OnUploadPhotoData() {
            //if (param != null && param is GetVouDtlResult) {
            //    GetVouDtlResult _result = param as GetVouDtlResult;
            OpenFileDialog _fileDialog = new OpenFileDialog();
            _fileDialog.Multiselect = true;
            _fileDialog.Filter = "Image files (*.jpg)|*.jpg";
            var ret = _fileDialog.ShowDialog();
            GlVouImageListResult = new List<GetGlVouImageListResult>();
            if (ret != null && ret.Value) {
                List<GetGlVouImageListResult> _gviLst = new List<GetGlVouImageListResult>();
                int _index = 0;
                foreach (Stream _fi in _fileDialog.OpenFiles()) {
                    var wPhoto = new BitmapImage();
                    wPhoto.BeginInit();
                    wPhoto.StreamSource = _fi;
                    wPhoto.EndInit();

                    int _longSide = Math.Max(wPhoto.PixelHeight, wPhoto.PixelWidth);
                    double _ratio = (_longSide >= ConstantString.IMAGERESOLUTION) ? (ConstantString.IMAGERESOLUTION / _longSide) : 1;
                    wPhoto.DecodePixelHeight = (int)(wPhoto.PixelHeight * _ratio);
                    wPhoto.DecodePixelWidth = (int)(wPhoto.PixelWidth * _ratio);
                    byte[] data;
                    JpegBitmapEncoder encoder = new JpegBitmapEncoder();
                    encoder.Frames.Add(BitmapFrame.Create(wPhoto));
                    using (MemoryStream ms = new MemoryStream()) {
                        _index++;
                        encoder.Save(ms);
                        data = ms.ToArray();
                        if (_fileDialog.OpenFiles().Length == _index)
                            wVouImage = ms.ToArray();
                    }

                    GlVouImageListResult.Add(new GetGlVouImageListResult { wData = (data == null) ? null : Convert.ToBase64String(data), wRecordState = 0 });
                }
            }
            //}
        }

        private void OnAutoGenData() {
            Check_ActionCodeProcess("CONFIRM", new ModelBase() { });
        }

        private void OnDeleteVoucherData() {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDeleteVoucher, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) == MessageBoxResult.OK) {
                //for(int i=0;i< VouDtlLstResult.Count; i++) {
                //    GetVouDtlResult _vvd = VouDtlLstResult[i];
                //    if (_vvd.RowID != 0) {
                //        DeletedVouDtlResult.Add(new GetVouDtlResult() {
                //            RowID = _vvd.RowID,
                //            wAcctCode = _vvd.wAcctCode,
                //            wAcctName = _vvd.wAcctName,
                //            wBalType = _vvd.wBalType,
                //            wCompName = _vvd.wCompName,
                //            wCompNo = _vvd.wCompNo,
                //            wCurrCode = _vvd.wCurrCode,
                //            wCurrRate = _vvd.wCurrRate,
                //            wDeptCode = _vvd.wDeptCode,
                //            wDeptName = _vvd.wDeptName,
                //            wIsAutoGen = _vvd.wIsAutoGen,
                //            wRefNo = _vvd.wRefNo,
                //            wShare = _vvd.wShare,
                //            wUpdBy = _vvd.wUpdBy,
                //            wUpdDt = _vvd.wUpdDt,
                //            wVouAmt = _vvd.wVouAmt,
                //            wVouAmtMain = _vvd.wVouAmtMain,
                //            wVouDesc = _vvd.wVouDesc,
                //            wEventCode = _vvd.wEventCode,
                //            wVouDtlId = _vvd.wVouDtlId,
                //            wVouId = _vvd.wVouId
                //        });
                //    }
                //    if (VouDtlLstResult != null) {
                //        VouDtlLstResult.Remove(_vvd);
                //        i--;
                //    }
                //}

                //ReloadAndCheckSumDataGrid();
                Check_ActionCodeProcess("DELETEVOU", new ModelBase() { });
            }
        }

        private void OnReviewData(object param) {
            Check_ActionCodeProcess("REVIEW", new ModelBase() { });
        }

        private void OnCompSelectionChangedData(object param) {
            if (IsPassiveUIEvent())
                return;

            if (param != null && param is GetVouDtlResult) {
                GetVouDtlResult _result = param as GetVouDtlResult;
                _result.wCompName = UcCompanyLst == null ? "" : UcCompanyLst.Where(x => x.Key == _result.wCompNo.ToString()).Select(s => s.Title).FirstOrDefault();
            }
            ReloadAndCheckSumDataGrid();
        }

        private void OnDeptCodeSelectionChangedData(object param) {
            if (IsPassiveUIEvent())
                return;

            if (param != null && param is GetVouDtlResult) {
                GetVouDtlResult _result = param as GetVouDtlResult;
                _result.wDeptName = GlDeptLstResult == null ? "" : GlDeptLstResult.Where(x => x.wDeptCode == _result.wDeptCode).Select(s => s.wDeptName).FirstOrDefault();
            }
            ReloadAndCheckSumDataGrid();
        }

        private void OnCurrCodeSelectionChangedData(object param) {
            if (IsPassiveUIEvent())
                return;

            if (param != null && param is GetVouDtlResult) {
                GetVouDtlResult _result = param as GetVouDtlResult;
                List<GetLatestCurrentResult> _lst = LatestCurrentResult == null ? null : LatestCurrentResult.Where(x => x.wCurrCode == (_result.wCurrCode == null ? "" : _result.wCurrCode)).ToList();
                if (_lst != null && _lst.Count > 0) {
                    _result.wCurrRate = (decimal)(_lst.FirstOrDefault().wCurrRate ?? 1);
                }

                SetCurrRateIsEnabled(_result);

                //這裡缺少DebitAmt獲取焦點的判斷
            }

            ReloadAndCheckSumDataGrid();
        }

        private void OnCreditAmtValueChangedData(object param) {
            if (IsPassiveUIEvent())
                return;

            if (param != null && param is GetVouDtlResult) {
                //GetVouDtlResult _result = param as GetVouDtlResult;
                //if (_result.wCreditAmt > 0) {
                //_result.wVouAmt = _result.wCreditAmt;
                //_result.wBalType = 'C';
                //}
            }
            ReloadAndCheckSumDataGrid();
            PreGenerateNewRecord();
        }

        private void OnDebitAmtValueChangedData(object param) {
            if (IsPassiveUIEvent())
                return;

            if (param != null && param is GetVouDtlResult) {
                //GetVouDtlResult _result = param as GetVouDtlResult;
                //if (_result.wDebitAmt > 0) {
                //    _result.wVouAmt = _result.wDebitAmt;
                //    _result.wBalType = 'D';
                //}
            }
            ReloadAndCheckSumDataGrid();
            PreGenerateNewRecord();
        }

        private void OnCurrRateValueChangedData(object param) {
            if (IsPassiveUIEvent())
                return;

            ReloadAndCheckSumDataGrid();
        }

        private void OnCurrCodeMouseUpData(object param) {
            ListView _lv = param as ListView;
            if (_lv != null) {
                List<GridViewRowPresenter> _gvrpList = _lv.GetVisualDescendants<GridViewRowPresenter>().ToList();
                if (GetListViewCellControl(_lv, 0, 7) is Xceed.Wpf.Toolkit.LongUpDown) {
                    Xceed.Wpf.Toolkit.LongUpDown _longUpDown = GetListViewCellControl(_lv, 0, 7) as Xceed.Wpf.Toolkit.LongUpDown;
                    _longUpDown.Focus();//LongUpDown獲取焦點有問題，這個一直是false,TextBox可以，所以這個先hold住
                }

                //if (GetListViewCellControl(_lv, 0, 9) is TextBox) {
                //    TextBox _longUpDown = GetListViewCellControl(_lv, 0, 9) as TextBox;
                //    _longUpDown.Focus();
                //    if (_longUpDown.IsFocused) {
                //        MessageBox.Show("");
                //    }
                //}
            }
        }

        private void OnLvMouseLeftButtonDownData(object param) {
            if (param != null && param is GetVouDtlResult) {
                SelectedVouDtlResult = param as GetVouDtlResult;
            }
        }

        private UIElement GetListViewCellControl(ListView lv, int rowIndex, int colIndex) {

            List<GridViewRowPresenter> _gvrpList = lv.GetVisualDescendants<GridViewRowPresenter>().ToList();

            if (_gvrpList == null ||
                _gvrpList.Count == 0 ||
                rowIndex < 0 ||
                rowIndex >= _gvrpList.Count ||
                colIndex < 0 ||
                colIndex >= ((GridView)lv.View).Columns.Count)
                return null;

            return VisualTreeHelper.GetChild(VisualTreeHelper.GetChild(_gvrpList[rowIndex], colIndex), 0) as UIElement;
        }

        private void PreGenerateNewRecord_Comp(int pNumOfRecord) {
            if (IsPassiveUIEvent())
                return;

            if (pNumOfRecord <= 0) {
                return;
            }
            IsBusy = true;
            GetUniqueIDRt _rt = new GetUniqueIDRt();
            _rt.pCompNo = 0;
            _rt.pTableName = "GlVouDtl";
            _rt.pNoOfRecord = pNumOfRecord;
            GetUniqueIDRp _u = _repository.GetUniqueID(_rt);
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0 && SelectedCompany != null) {
                    int _compNo = -1;
                    if (!Int32.TryParse(SelectedCompany.Key, out _compNo)) {
                        IsBusy = false;
                        return;
                    }
                    if (_compNo < 0) {
                        IsBusy = false;
                        return;
                    }
                    string _coa = null;
                    if (_compNo == 0) {
                        _coa = SelectedCOAOptionResult == null ? null : SelectedCOAOptionResult.wAcctCode;
                    }

                    RemoveLastEmptyEntry();

                    GetUniqueIDResult _r = _u.wLst.FirstOrDefault();

                    for (int i = CompRecordValue - 1; i >= 0; i--) {
                        int _id = (int)(_r.wUniqueID ?? 0) - i;

                        if (i < 0)
                            continue;

                        if (ParamIn != null && ParamIn.bData is GetVouListResult) {

                            GetVouDtlResult _vd = new GetVouDtlResult() { wVouId = (ParamIn.bData as GetVouListResult).wVouId, wVouDtlId = _id, wCompNo = _compNo, wCompName = UcCompanyLst.Where(x => x.Key == _compNo.ToString()).Select(s => s.Title).FirstOrDefault(), wCurrCode = SelectedFxMasterResult.wCurrCode, wDeptCode = "", wUpdDt = DateTime.UtcNow.AddHours(8), wAcctCode = _coa, wRecordState = 0 };
                            SetCurrRateIsEnabled(_vd);
                            _vd.PropertyChanged += VouDtl_PropertyChanged;
                            _vd.wCurrRate = LatestCurrentResult.Where(w => w.wCurrCode == SelectedFxMasterResult.wCurrCode).Select(s => s.wCurrRate).FirstOrDefault() ?? 0;
                            VouDtlLstResult.Add(_vd);
                        }
                    }

                    PreGenerateNewRecord();
                }
                IsBusy = false;
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                IsBusy = false;
            }
        }

        private void PreGenerateNewRecord_Coa(int pNumOfRecord) {
            if (IsPassiveUIEvent())
                return;

            if (pNumOfRecord <= 0) {
                return;
            }

            IsBusy = true;
            GetUniqueIDRt _rt = new GetUniqueIDRt();
            _rt.pCompNo = 0;
            _rt.pTableName = "GlVouDtl";
            _rt.pNoOfRecord = pNumOfRecord;
            GetUniqueIDRp _u = _repository.GetUniqueID(_rt);
            if (_u.msg == "OK") {
                if (_u.wRecordCount > 0 && SelectedCOAOptionResult != null) {
                    string _coa = SelectedCOAOptionResult == null ? null : SelectedCOAOptionResult.wAcctCode;
                    if (string.IsNullOrEmpty(_coa)) {
                        IsBusy = false;
                        return;
                    }

                    RemoveLastEmptyEntry();
                    GetUniqueIDResult _r = _u.wLst.FirstOrDefault();

                    for (int i = COARecordValue - 1; i >= 0; i--) {
                        int _id = (int)(_r.wUniqueID ?? 0) - i;

                        if (i < 0)
                            continue;

                        if (ParamIn != null && ParamIn.bData is GetVouListResult) {

                            GetVouDtlResult _vd = new GetVouDtlResult() { wVouId = (ParamIn.bData as GetVouListResult).wVouId, wVouDtlId = _id, wAcctCode = _coa, wCurrCode = SelectedFxMasterResult.wCurrCode, wDeptCode = "", wUpdDt = DateTime.UtcNow.AddHours(8), wRecordState = 0 };
                            SetCurrRateIsEnabled(_vd);
                            _vd.PropertyChanged += VouDtl_PropertyChanged;
                            _vd.wCurrRate = LatestCurrentResult.Where(s => s.wCurrCode == SelectedFxMasterResult.wCurrCode).Select(s => s.wCurrRate).FirstOrDefault() ?? 0;
                            VouDtlLstResult.Add(_vd);
                        }
                    }

                    PreGenerateNewRecord();
                }
                IsBusy = false;
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                IsBusy = false;
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            RealSaveData(pActionType);
        }

        private void AddData() {
            PreGenerateNewRecord();
        }

        private bool DeptInputCheck() {
            var _tmp = VouDtlLstResult.Where(q => q.wCompNo == 0 && q.wDeptCode == "");

            if (_tmp.Count() > 0)
                return false;

            return true;
        }

        private CheckDebitCreditSumResultType ReloadAndCheckSumDataGrid() {
            var _qManualInput = from record in VouDtlLstResult
                                group record by new { record.wBalType, record.wCompName, record.wDeptCode, record.wIsAutoGen, record.wCurrCode } into temp
                                select new {
                                    wCurrCode = temp.Key.wCurrCode,
                                    wCompName = temp.Key.wCompName,
                                    wDeptCode = temp.Key.wDeptCode,
                                    wDebitAmt = decimal.Round((decimal)temp.Where(w => w.wBalType == 'D').Sum(s => Math.Round((s.wVouAmt ?? 0) / ((s.wCurrRate == 0) ? 1 : (s.wCurrRate ?? 1)), 0)), 2),
                                    wCreditAmt = decimal.Round((decimal)temp.Where(w => w.wBalType == 'C').Sum(s => Math.Round((s.wVouAmt ?? 0) / ((s.wCurrRate == 0) ? 1 : (s.wCurrRate ?? 1)), 0)), 2),
                                    wIsAutoGen = temp.Key.wIsAutoGen
                                };

            var _query = from record in VouDtlLstResult
                         group record by new { record.wBalType, record.wCompName, record.wDeptCode, record.wIsAutoGen } into temp
                         select new {
                             wCompName = temp.Key.wCompName,
                             wDeptCode = temp.Key.wDeptCode,
                             wDebitAmt = decimal.Round((decimal)temp.Where(w => w.wBalType == 'D').Sum(s => Math.Round((s.wVouAmt ?? 0) / ((s.wCurrRate == 0) ? 1 : (s.wCurrRate ?? 1)), 0)), 2),
                             wCreditAmt = decimal.Round((decimal)temp.Where(w => w.wBalType == 'C').Sum(s => Math.Round((s.wVouAmt ?? 0) / ((s.wCurrRate == 0) ? 1 : (s.wCurrRate ?? 1)), 0)), 2),
                             wIsAutoGen = temp.Key.wIsAutoGen
                         };

            var _sumQuery = from record in _query
                            group record by new { record.wCompName, record.wDeptCode } into temp
                            select new SumValuesModel {
                                wCompName = temp.Key.wCompName,
                                wDeptCode = temp.Key.wDeptCode,
                                wDebitAmt = temp.Sum(s => s.wDebitAmt),
                                wCreditAmt = temp.Sum(s => s.wCreditAmt),
                            };

            VoucherSumResult = new ObservableCollection<SumValuesModel>(_sumQuery);

            totalDebitAmt = _query.Where(w => w.wIsAutoGen != "Y").Sum(s => s.wDebitAmt) == null ? 0 : (decimal)_query.Where(w => w.wIsAutoGen != "Y").Sum(s => s.wDebitAmt);
            totalCreditAmt = _query.Where(w => w.wIsAutoGen != "Y").Sum(s => s.wCreditAmt) == null ? 0 : (decimal)_query.Where(w => w.wIsAutoGen != "Y").Sum(s => s.wCreditAmt);

            var _q = _qManualInput.Where(w => w.wIsAutoGen != "Y");
            string _wCurrCode = _qManualInput.Select(s => s.wCurrCode).FirstOrDefault();
            decimal _debit = _q.Sum(s => s.wDebitAmt) == null ? 0 : (decimal)_q.Sum(s => s.wDebitAmt);
            decimal _credit = _q.Sum(s => s.wCreditAmt) == null ? 0 : (decimal)_q.Sum(s => s.wCreditAmt);

            TotalAmtStr = Lang.txtInputTotal + ": " + _debit.ToString(ConstantString.STR_AMT_FORMAT_SHORT) + "(" + _wCurrCode + Lang.txtAccountingDebit + "), " + _credit.ToString(ConstantString.STR_AMT_FORMAT_SHORT) + "(" + _wCurrCode + Lang.txtAccountingCredit + ")";

            if (totalCreditAmt == 0 && totalDebitAmt == 0)
                return CheckDebitCreditSumResultType.BothZero;

            bool _moreThanOneCurr = VouDtlLstResult.GroupBy(x => x.wCurrCode).Count() > 1;

            return _moreThanOneCurr ? CheckDebitCreditSumResultType.MoreThanOneCurrency : (_sumQuery.Where(w => w.wDebitAmt != w.wCreditAmt).Count() == 0) ? CheckDebitCreditSumResultType.Balanced :
                   (totalDebitAmt != 0 && totalCreditAmt != 0) ? CheckDebitCreditSumResultType.NotBalancedWithBothSideInput : CheckDebitCreditSumResultType.NotBalancedWithOneSideInput;
        }

        private bool IsRollexImport() {
            return (ParamIn != null && ParamIn is EditGlVouMessage && (ParamIn as EditGlVouMessage).AccountingSummaryValuesResult != null);
        }

        bool IsPassiveUIEvent() {
            return isLoadingRow || isAutoGenProcessing;
        }

        private void RemoveLastEmptyEntry() {
            GetVouDtlResult _last = VouDtlLstResult.Last();
            if (_last.wCurrCode == null && _last.RowID == 0) {
                VouDtlLstResult.Remove(_last);
            }
        }

        private void ResetData() {
            SelectedCompany = null;
            SelectedCOAOptionResult = null;
            CompRecordValue = 0;
            COARecordValue = 0;
        }

        private void DeleteData() {
            if (SelectedVouDtlResult != null) {
                if (SelectedVouDtlResult.RowID != 0) {
                    DeletedVouDtlResult.Add(SelectedVouDtlResult);
                }
                VouDtlLstResult.Remove(SelectedVouDtlResult);
                PreGenerateNewRecord();
                ReloadAndCheckSumDataGrid();
            }
        }

        private void SaveData() {
            if (!DeptInputCheck()) {
                ShowMessage(DialogType.Error, Lang.msgDeptNoRequired);
                return;
            }

            List<GetVouDtlResult> _vouLst = VouDtlLstResult.Where(w => w.wVouAmtMain <= 0 || w.wVouAmtMain == null).ToList();
            if ((!IsRollexImport()) && _vouLst.Count > 0) {
                VouDtlLstResult.Remove(_vouLst.Last());
            }

            CheckDebitCreditSumResultType _rslt = ReloadAndCheckSumDataGrid();
            if (_rslt == CheckDebitCreditSumResultType.MoreThanOneCurrency) {
                ShowMessage(DialogType.Caution, Lang.global_msgMoreThanOneCurrency);
                PreGenerateNewRecord();
                return;
            } else if (_rslt == CheckDebitCreditSumResultType.NotBalancedWithBothSideInput) {
                ShowMessage(DialogType.Caution, Lang.global_msgDebitCreditMistmatch);
                PreGenerateNewRecord();
                return;
            } else if (_rslt == CheckDebitCreditSumResultType.BothZero) {
                ShowMessage(DialogType.Caution, Lang.global_msgBothCreditDebitZeroh);
                PreGenerateNewRecord();
                return;
            } else if (_rslt == CheckDebitCreditSumResultType.NotBalancedWithOneSideInput) {
                if (IsRollexImport()) {
                    ShowMessage(DialogType.Caution, Lang.global_msgDebitCreditMistmatchRollexImport);
                    return;
                } else {
                    GetVouDtlResult _vd = new GetVouDtlResult() { wVouId = GlVou_ByRowIDResult.wVouId };
                    _vd.wCurrCode = "HKD";
                    _vd.wCurrRate = 1;
                    _vd.wBalType = (totalCreditAmt == 0) ? 'C' : (totalDebitAmt == 0) ? 'D' : ' ';

                    if (CreatePopup(typeof(Accounting.View.Popup.ActionVouDtlView), "", new EditGlVouMessage() { bData = GlVou_ByRowIDResult, VouDtlResult = _vd, IsAutoGenerated = true }, true)) {
                        AutoGenerate(_vd);//這里要看一下 _vd 是否在彈窗裡面修改了
                    } else {
                        PreGenerateNewRecord();
                    }
                    return;
                }
            }

            RealSaveData(ParamIn.bActionType.ToString());
        }

        private void AutoGenerate(GetVouDtlResult _result) {
            List<GetVouDtlResult> _deleteLst = VouDtlLstResult.Where(w => w.wIsAutoGen == "Y").ToList();
            foreach (GetVouDtlResult _vvd in _deleteLst) {
                if (_vvd.RowID != 0) {
                    DeletedVouDtlResult.Add(new GetVouDtlResult {
                        RowID = _vvd.RowID,
                        wAcctCode = _vvd.wAcctCode,
                        wAcctName = _vvd.wAcctName,
                        wBalType = _vvd.wBalType,
                        wCompName = _vvd.wCompName,
                        wCompNo = _vvd.wCompNo,
                        wCurrCode = _vvd.wCurrCode,
                        wCurrRate = _vvd.wCurrRate,
                        wDeptCode = _vvd.wDeptCode,
                        wDeptName = _vvd.wDeptName,
                        wIsAutoGen = _vvd.wIsAutoGen,
                        wRefNo = _vvd.wRefNo,
                        wShare = _vvd.wShare,
                        wUpdBy = _vvd.wUpdBy,
                        wUpdDt = _vvd.wUpdDt,
                        wVouAmt = _vvd.wVouAmt,
                        wVouAmtMain = _vvd.wVouAmtMain,
                        wVouDesc = _vvd.wVouDesc,
                        wEventCode = _vvd.wEventCode,
                        wVouDtlId = _vvd.wVouDtlId,
                        wVouId = _vvd.wVouId
                    });
                    VouDtlLstResult.Remove(_vvd);
                }
            }

            //Remove pregen record
            List<GetVouDtlResult> _vouLst = VouDtlLstResult.Where(w => w.wVouAmtMain <= 0 || w.wVouAmtMain == null).ToList();
            if (_vouLst.Count > 0) {
                VouDtlLstResult.Remove(_vouLst.Last());
            }

            var _query = from record in VouDtlLstResult
                             //group record by new { record.RowID, record.wBalType, record.wCompNo, record.wCompName, record.wDeptCode, record.wDeptName, record.wCurrCode, record.wCurrRate } into temp
                             //group record by new { record.RowID } into temp
                         select new {
                             wCompNo = record.wCompNo,
                             wCompName = record.wCompName,
                             wDeptCode = record.wDeptCode,
                             wDeptName = record.wDeptName,
                             wBalType = record.wBalType,
                             wCurrCode = record.wCurrCode,
                             wCurrRate = record.wCurrRate,
                             wDebitAmtInput = (record.wBalType == 'D') ? record.wVouAmt : 0,
                             wCreditAmtInput = (record.wBalType == 'C') ? record.wVouAmt : 0,
                             wDebitAmtMain = (record.wBalType == 'D') ? record.wVouAmtMain : 0,
                             wCreditAmtMain = (record.wBalType == 'C') ? record.wVouAmtMain : 0,
                         };

            var _queryInsert = _query.Where(w => (w.wDebitAmtMain == 0 && w.wCreditAmtMain > 0) || (w.wDebitAmtMain > 0 && w.wCreditAmtMain == 0)).ToList();
            //Set the flag preventing auto pre gen
            isAutoGenProcessing = true;

            //Add all fields for balancing
            for (int i = 0; i < _queryInsert.Count; i++) {
                GetVouDtlResult _gvdNew = new GetVouDtlResult() {
                    wCompName = _queryInsert[i].wCompName,
                    wCompNo = _queryInsert[i].wCompNo,
                    wDeptCode = _queryInsert[i].wDeptCode,
                    wAcctCode = _result.wAcctCode,
                    wShare = new byte(),
                    wRefNo = "",
                    wVouDesc = "",
                    wEventCode = "",
                    wBalType = (_queryInsert[i].wBalType == 'D') ? 'C' : 'D',
                    wVouAmt = (_queryInsert[i].wBalType == 'D') ? _queryInsert[i].wDebitAmtInput : _queryInsert[i].wCreditAmtInput,
                    wCurrCode = _queryInsert[i].wCurrCode,//"HKD",
                    wCurrRate = _queryInsert[i].wCurrRate,//1,
                    wVouAmtMain = (decimal)((_queryInsert[i].wBalType == 'D') ? _queryInsert[i].wDebitAmtMain : _queryInsert[i].wCreditAmtMain),
                    //wVouImage = null,
                    wIsAutoGen = "Y",
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    wRecordState = 0
                };

                VouDtlLstResult.Add(_gvdNew);

                _gvdNew.wCompName = _queryInsert[i].wCompName;
                _gvdNew.wCompNo = _queryInsert[i].wCompNo;
                _gvdNew.wDeptCode = _queryInsert[i].wDeptCode;
                _gvdNew.wAcctCode = _result.wAcctCode;
                _gvdNew.wCurrCode = _queryInsert[i].wCurrCode;
                SetCurrRateIsEnabled(_gvdNew);

                _gvdNew.PropertyChanged += VouDtl_PropertyChanged;
            }

            isAutoGenProcessing = false;

            SaveData();
        }

        private async void RealSaveData(string _actionType) {
            if (_actionType == "DELETEVOU") {
                for (int i = 0; i < VouDtlLstResult.Count; i++) {
                    GetVouDtlResult _vvd = VouDtlLstResult[i];
                    if (_vvd.RowID != 0) {
                        DeletedVouDtlResult.Add(new GetVouDtlResult() {
                            RowID = _vvd.RowID,
                            wAcctCode = _vvd.wAcctCode,
                            wAcctName = _vvd.wAcctName,
                            wBalType = _vvd.wBalType,
                            wCompName = _vvd.wCompName,
                            wCompNo = _vvd.wCompNo,
                            wCurrCode = _vvd.wCurrCode,
                            wCurrRate = _vvd.wCurrRate,
                            wDeptCode = _vvd.wDeptCode,
                            wDeptName = _vvd.wDeptName,
                            wIsAutoGen = _vvd.wIsAutoGen,
                            wRefNo = _vvd.wRefNo,
                            wShare = _vvd.wShare,
                            wUpdBy = _vvd.wUpdBy,
                            wUpdDt = _vvd.wUpdDt,
                            wVouAmt = _vvd.wVouAmt,
                            wVouAmtMain = _vvd.wVouAmtMain,
                            wVouDesc = _vvd.wVouDesc,
                            wEventCode = _vvd.wEventCode,
                            wVouDtlId = _vvd.wVouDtlId,
                            wVouId = _vvd.wVouId
                        });
                    }
                    if (VouDtlLstResult != null) {
                        VouDtlLstResult.Remove(_vvd);
                        i--;
                    }
                }

                ReloadAndCheckSumDataGrid();
            }

            if (_actionType == "INSERT" || _actionType == "EDIT" || _actionType == "DELETE" || _actionType == "DELETEVOU") {
                IsBusy = true;

                if (_actionType == "INSERT")
                    GlVou_ByRowIDResult.wRecordState = 0;
                else if (_actionType == "EDIT")
                    GlVou_ByRowIDResult.wRecordState = 1;
                else if (_actionType == "DELETE")
                    GlVou_ByRowIDResult.wRecordState = 2;
                else if (_actionType == "DELETEVOU")
                    GlVou_ByRowIDResult.wRecordState = 2;
                else
                    GlVou_ByRowIDResult.wRecordState = -1;
                GlVou_ByRowIDResult.wUpdBy = base.UpdateUserRid ?? 0;
                GlVou_ByRowIDResult.wUpdDt = DateTime.UtcNow.AddHours(8);
                GlVou_ByRowIDResult.wRemark = Remark;
                GlVou_ByRowIDResult.wVouDate = VouDate;
                GlVou_ByRowIDResult.wVouPrefix = SelectedPrefixResult == null ? "" : SelectedPrefixResult.wVouPrefix;
                GlVou_ByRowIDResult.wVouYearMth = GlVou_ByRowIDResult.wVouDate == null ? "" : ((DateTime)GlVou_ByRowIDResult.wVouDate).ToString(ConstantString.STR_DATE_YEARMTH);

                List<GetVouDtlResult> _gvdLst = new List<GetVouDtlResult>();
                foreach (GetVouDtlResult _vvd in VouDtlLstResult) {
                    _gvdLst.Add(new GetVouDtlResult() {
                        RowID = _vvd.RowID,
                        wAcctCode = _vvd.wAcctCode,
                        wAcctName = _vvd.wAcctName,
                        wBalType = _vvd.wBalType,
                        wCompName = _vvd.wCompName,
                        wCompNo = _vvd.wCompNo,
                        wCurrCode = _vvd.wCurrCode,
                        wCurrRate = _vvd.wCurrRate,
                        wDeptCode = _vvd.wDeptCode ?? "",
                        wDeptName = _vvd.wDeptName,
                        wIsAutoGen = _vvd.wIsAutoGen,
                        wRefNo = _vvd.wRefNo,
                        wShare = _vvd.wShare,
                        wUpdBy = base.UpdateUserRid ?? 0,
                        wUpdDt = _vvd.wUpdDt,
                        wVouAmt = _vvd.wVouAmt,
                        wVouAmtMain = _vvd.wVouAmtMain,
                        wVouDesc = _vvd.wVouDesc,
                        wEventCode = _vvd.wEventCode,
                        wVouId = _vvd.wVouId,
                        wVouDtlId = _vvd.wVouDtlId,
                        wRecordState = _vvd.wRecordState
                    });
                }

                foreach (GetVouDtlResult _gvd in DeletedVouDtlResult) {
                    _gvd.wRecordState = 2;
                    _gvd.wUpdBy = base.UpdateUserRid ?? 0;
                    _gvd.wUpdDt = DateTime.UtcNow.AddHours(8);
                    _gvdLst.Add(_gvd);
                }

                if (GlVou_ByRowIDResult != null || _gvdLst.Count > 0) {
                    if (_gvdLst.Count(c => c.wAcctCode == "" || c.wAcctCode == null) > 0) {
                        ShowMessage(DialogType.Caution, Lang.global_msgInputAccCode);
                        IsBusy = false;
                        return;
                    } else if (_gvdLst.Count(c => c.wCompNo < 0 || c.wCompNo == null) > 0) {
                        ShowMessage(DialogType.Caution, Lang.global_msgInputComp);
                        IsBusy = false;
                        return;
                    } else if (_gvdLst.Count(c => c.wCurrCode == "" || c.wCurrCode == null) > 0) {
                        ShowMessage(DialogType.Caution, Lang.global_msgInputCurrCode);
                        IsBusy = false;
                        return;
                    }
                }

                if (GlVou_ByRowIDResult.wRecordState == 2) {
                    //这里是删除所有的VouDlt里面的信息
                    GetGlVouDtl_ByVouIDRt _rt = new GetGlVouDtl_ByVouIDRt() { pVouID = GlVou_ByRowIDResult.wVouId };
                    GetGlVouDtl_ByVouIDRp _c = await _repository.GetGlVouDtl_ByVouID(_rt);
                    if (_c.msg == "OK") {
                        _gvdLst.Clear();
                        if (_c.wRecordCount > 0) {
                            List<GetGlVouDtl_ByVouIDResult> GlVouDtl_ByVouIDLstResult = _c.wLst.ToList();

                            foreach (GetGlVouDtl_ByVouIDResult _result in GlVouDtl_ByVouIDLstResult) {
                                _gvdLst.Add(new GetVouDtlResult() {
                                    RowID = _result.RowID,
                                    wAcctCode = _result.wAcctCode,
                                    wAcctName = "",
                                    wBalType = _result.wBalType,
                                    wCompName = "",
                                    wCompNo = _result.wCompNo,
                                    wCurrCode = _result.wCurrCode,
                                    wCurrRate = _result.wCurrRate,
                                    wDeptCode = _result.wDeptCode ?? "",
                                    //wDeptName = _result.wDeptName,
                                    //wIsAutoGen = _result.wIsAutoGen,
                                    wRefNo = _result.wRefNo,
                                    wShare = _result.wShare,
                                    wUpdBy = base.UpdateUserRid ?? 0,
                                    wUpdDt = DateTime.UtcNow.AddHours(8),
                                    wVouAmt = _result.wVouAmt,
                                    wVouAmtMain = _result.wVouAmtMain,
                                    wVouDesc = _result.wVouDesc,
                                    wEventCode = _result.wEventCode,
                                    wVouId = _result.wVouId,
                                    wVouDtlId = _result.wVouDtlId,
                                    wRecordState = 2
                                });
                            }

                        }
                    }

                }

                if (GlVouImageListResult != null && GlVouImageListResult.Count != 0) {//圖片要加更新時間
                    foreach (GetGlVouImageListResult _result in GlVouImageListResult) {
                        _result.wUpdDt = DateTime.UtcNow.AddHours(8);
                    }
                }

                GlVouCUDRt _glVouCUDRt = new GlVouCUDRt();
                _glVouCUDRt.pGlVouLstData = (new List<GetGlVou_ByRowIDResult>() { GlVou_ByRowIDResult }).ToArray();
                _glVouCUDRt.pGlVouDtlLstData = _gvdLst.ToArray();
                _glVouCUDRt.pGlVouImageListData = GlVouImageListResult == null ? null : GlVouImageListResult.ToArray();
                //圖片部分記得處理
                _glVouCUDRt.pSessionInfo = "";

                OnlyMsgRp _rtn = await _repository.GlVouCUD(_glVouCUDRt);
                if (_rtn.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    base.Run_CloseCommand();
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                }

                IsBusy = false;

            } else if (_actionType == "REVIEW") {
                IsBusy = true;
                if (GlVou_ByRowIDResult.wUpdBy != (base.UpdateUserRid ?? 0)) {
                    SetVoucherReviewStatusRt _reviewRt = new SetVoucherReviewStatusRt();
                    _reviewRt.pRowID = GlVou_ByRowIDResult.RowID;
                    _reviewRt.pIsReviewed = "Y";
                    _reviewRt.pUpdateUserRid = base.UpdateUserRid ?? 0;

                    OnlyMsgRp _rtn = await _repository.SetVoucherReviewStatus(_reviewRt);
                    if (_rtn.msg == "OK") {
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        base.Run_CloseCommand();
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn.msg);
                    }
                } else {
                    ShowMessage(DialogType.Caution, Lang.global_msgReviewDifUpdby);
                }

                IsBusy = false;
            } else if (_actionType == "CONFIRM") {
                if (!(ParamIn != null || ParamIn.bData is GetVouListResult)) {
                    return;
                }

                if (SelectedCompany != null) {
                    int _compNo = -1;
                    if (Int32.TryParse(SelectedCompany.Key, out _compNo)) {
                        if (_compNo >= 0) {
                            PreGenerateNewRecord_Comp(CompRecordValue);
                            ReloadAndCheckSumDataGrid();//點擊確定的時候公司要跟著變
                        }
                    }
                }
                if (SelectedCOAOptionResult != null) {
                    string _coa = SelectedCOAOptionResult == null ? "" : SelectedCOAOptionResult.wAcctCode;

                    if (!string.IsNullOrEmpty(_coa)) {
                        PreGenerateNewRecord_Coa(COARecordValue);
                    }
                }
            }
        }

        private void SetCurrRateIsEnabled(GetVouDtlResult _result) {
            if (_result != null) {
                if (string.IsNullOrEmpty(_result.wCurrCode) || (_result.wCurrCode != null && (_result.wCurrCode.Equals("HKD") || _result.wCurrCode.Equals("MOP")))) {
                    _result.CurrRateIsEnabled = false;
                } else {
                    _result.CurrRateIsEnabled = true;
                }
            }
        }
        #endregion
    }
}
