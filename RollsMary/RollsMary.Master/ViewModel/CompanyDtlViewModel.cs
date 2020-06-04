using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Collections.Specialized;
using System.Linq;
using System.Windows.Input;
using GalaSoft.MvvmLight.Command;
using Newtonsoft.Json;
using RollsMary.Base.Model;
using RollsMary.Master.MasterService;
using RollsMary.Master.Model;
using RollsMary.Master.Service;
using RollsMary.Master.View;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Master.ViewModel {
    public class CompanyDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CompanyDtlViewModel>(TypeKey);
        }

        private MasterRepository _repository = new MasterRepository();
        private struct MangeTel {
            public const string Type = "MANAGE";
            public const string GRP_MANAGE_TEL = "SMS_GRP_MANAGE_TEL_";
            public const string GRP_MANAGE_MARKETING = "SMS_GRP_MANAGE_MARKETING_";
            public const string GRP_MANAGE_CAGESTAFF = "SMS_GRP_MANAGE_CAGESTAFF_";
            public const string GRP_MANAGE_ENQUIRYTEL = "SMS_GRP_MANAGE_ENQUIRYTEL_";
        }
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.COMPANYDTL;
            SetDtlTitleName(Lang.txtCompanyDtl);
            //@@ ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }
        void NotifyCollectionChanged(object sender, NotifyCollectionChangedEventArgs e) {

            IsDirty = true;
        }

        public override void Preload() {

            UsrTel = new DataList<GetUsrSMSTel_ByCompNo_ManageResult>();
            UsrTel_Display = new ObservableCollection<SMSTelModel>();

            UsrSMSStaff = new DataList<GetUsrSMSTel_ByCompNo_ManageResult>();
            UsrSMSStaff_Display = new ObservableCollection<SMSTelModel>();

            UsrSMSStaffCage = new DataList<GetUsrSMSTel_ByCompNo_ManageResult>();
            UsrSMSStaffCage_Display = new ObservableCollection<SMSTelModel>();

            UsrEnquiryTel = new DataList<GetUsrSMSTel_ByCompNo_ManageResult>();
            UsrEnquiryTel_Display = new ObservableCollection<SMSTelModel>();

            VIPMemClubMapping = new DataList<GetCompVIPMembershipClubResult>();
            VIPMemClubMapping_Display = new ObservableCollection<CompMemberClubMappingModel>();

            CompanyCoverage = new ObservableCollection<GetCompanyCoverageResult>();

            //VIPMemClubLst = VIPMembershipClubOptLst.Options;

            LoadData();

            base.Preload();
            IsDirty = false;

        }

        public ICommand _AddTel;
        public ICommand AddTel {
            get {
                if (_AddTel == null) {
                    _AddTel = new RelayCommand(
                       () => this.OnAddTelCommand(),
                      () => true);
                }
                return _AddTel;
            }
        }

        public ICommand _AddSMSStaff;
        public ICommand AddSMSStaff {
            get {
                if (_AddSMSStaff == null) {
                    _AddSMSStaff = new RelayCommand(
                       () => this.OnAddSMSStaffCommand(),
                      () => true);
                }
                return _AddSMSStaff;
            }
        }

        public ICommand _AddSMSStaffCage;
        public ICommand AddSMSStaffCage {
            get {
                if (_AddSMSStaffCage == null) {
                    _AddSMSStaffCage = new RelayCommand(
                       () => this.OnAddSMSStaffCageCommand(),
                      () => true);
                }
                return _AddSMSStaffCage;
            }
        }

        public ICommand _AddEnquiryTel;
        public ICommand AddEnquiryTel {
            get {
                if (_AddEnquiryTel == null) {
                    _AddEnquiryTel = new RelayCommand(
                       () => this.OnAddEnquiryTelCommand(),
                      () => true);
                }
                return _AddEnquiryTel;
            }
        }

        public ICommand _AddVIPMemClubMapping;
        public ICommand AddVIPMemClubMapping {
            get {
                if (_AddVIPMemClubMapping == null) {
                    _AddVIPMemClubMapping = new RelayCommand(
                       () => this.OnAddVIPMemClubMappingCommand(),
                      () => true);
                }
                return _AddVIPMemClubMapping;
            }
        }

        public ICommand _AddCompanyCoverage;
        public ICommand AddCompanyCoverage {
            get {
                if (_AddCompanyCoverage == null) {
                    _AddCompanyCoverage = new RelayCommand(
                       () => this.OnAddCompanyCoverageCommand(),
                      () => true);
                }
                return _AddCompanyCoverage;
            }
        }

        public ICommand _DelTel;
        public ICommand DelTel {
            get {
                if (_DelTel == null) {
                    _DelTel = new RelayCommand<SMSTelModel>(
                       (param) => this.OnDelTelCommand(param));
                }
                return _DelTel;
            }
        }

        public ICommand _DelSMSStaff;
        public ICommand DelSMSStaff {
            get {
                if (_DelSMSStaff == null) {
                    _DelSMSStaff = new RelayCommand<SMSTelModel>(
                       (param) => this.OnDelSMSStaffCommand(param));
                }
                return _DelSMSStaff;
            }
        }

        public ICommand _DelSMSStaffCage;
        public ICommand DelSMSStaffCage {
            get {
                if (_DelSMSStaffCage == null) {
                    _DelSMSStaffCage = new RelayCommand<SMSTelModel>(
                       (param) => this.OnDelSMSStaffCageCommand(param));
                }
                return _DelSMSStaffCage;
            }
        }

        public ICommand _EditCompanyCoverage;
        public ICommand EditCompanyCoverage {
            get {
                if (_EditCompanyCoverage == null) {
                    _EditCompanyCoverage = new RelayCommand<GetCompanyCoverageResult>(
                       (param) => this.OnEditCompanyCoverage(param));
                }
                return _EditCompanyCoverage;
            }
        }

        public ICommand _DelCompanyCoverage;
        public ICommand DelCompanyCoverage {
            get {
                if (_DelCompanyCoverage == null) {
                    _DelCompanyCoverage = new RelayCommand<GetCompanyCoverageResult>(
                       (param) => this.OnDelCompanyCoverage(param));
                }
                return _DelCompanyCoverage;
            }
        }

        public ICommand _DelEnquiryTel;
        public ICommand DelEnquiryTel {
            get {
                if (_DelEnquiryTel == null) {
                    _DelEnquiryTel = new RelayCommand<SMSTelModel>(
                       (param) => this.OnDelEnquiryTelCommand(param));
                }
                return _DelEnquiryTel;
            }
        }

        public ICommand _DelVIPMemClubMapping;
        public ICommand DelVIPMemClubMapping {
            get {
                if (_DelVIPMemClubMapping == null) {
                    _DelVIPMemClubMapping = new RelayCommand<CompMemberClubMappingModel>(
                       (param) => this.OnDelVIPMemClubMappingCommand(param));
                }
                return _DelVIPMemClubMapping;
            }
        }

        private DataList<GetUsrSMSTel_ByCompNo_ManageResult> __UsrTel;
        public DataList<GetUsrSMSTel_ByCompNo_ManageResult> UsrTel {
            get { return __UsrTel; }
            set {
                Set(() => UsrTel, ref __UsrTel, value);
            }
        }

        private List<long> DelUsrTel = new List<long>();
        private ObservableCollection<SMSTelModel> oldUsrTel_Display;
        private ObservableCollection<SMSTelModel> __UsrTel_Display;
        public ObservableCollection<SMSTelModel> UsrTel_Display {
            get { return __UsrTel_Display; }
            set {
                Set(() => UsrTel_Display, ref __UsrTel_Display, value);
            }
        }

        private DataList<GetUsrSMSTel_ByCompNo_ManageResult> __UsrSMSStaff;
        private DataList<GetUsrSMSTel_ByCompNo_ManageResult> oldUsrSMSStaff;
        public DataList<GetUsrSMSTel_ByCompNo_ManageResult> UsrSMSStaff {
            get { return __UsrSMSStaff; }
            set {
                Set(() => UsrSMSStaff, ref __UsrSMSStaff, value);
            }
        }
        private List<long> DelUsrSMSStaff = new List<long>();
        private ObservableCollection<SMSTelModel> __UsrSMSStaff_Display;
        private ObservableCollection<SMSTelModel> oldUsrSMSStaff_Display;
        public ObservableCollection<SMSTelModel> UsrSMSStaff_Display {
            get { return __UsrSMSStaff_Display; }
            set {
                Set(() => UsrSMSStaff_Display, ref __UsrSMSStaff_Display, value);
            }
        }

        private DataList<GetUsrSMSTel_ByCompNo_ManageResult> __UsrSMSStaffCage;
        private DataList<GetUsrSMSTel_ByCompNo_ManageResult> oldUsrSMSStaffCage;
        public DataList<GetUsrSMSTel_ByCompNo_ManageResult> UsrSMSStaffCage {
            get { return __UsrSMSStaffCage; }
            set {
                Set(() => UsrSMSStaffCage, ref __UsrSMSStaffCage, value);
            }
        }
        private List<long> DelUsrSMSStaffCage = new List<long>();
        private ObservableCollection<SMSTelModel> __UsrSMSStaffCage_Display;
        private ObservableCollection<SMSTelModel> oldUsrSMSStaffCage_Display;
        public ObservableCollection<SMSTelModel> UsrSMSStaffCage_Display {
            get { return __UsrSMSStaffCage_Display; }
            set {
                Set(() => UsrSMSStaffCage_Display, ref __UsrSMSStaffCage_Display, value);
            }
        }

        private DataList<GetUsrSMSTel_ByCompNo_ManageResult> __UsrEnquiryTel;
        private DataList<GetUsrSMSTel_ByCompNo_ManageResult> oldUsrEnquiryTel;
        public DataList<GetUsrSMSTel_ByCompNo_ManageResult> UsrEnquiryTel {
            get { return __UsrEnquiryTel; }
            set {
                Set(() => UsrEnquiryTel, ref __UsrEnquiryTel, value);
            }
        }
        private List<long> DelUsrEnquiryTel = new List<long>();
        private ObservableCollection<SMSTelModel> __UsrEnquiryTel_Display;
        private ObservableCollection<SMSTelModel> oldUsrEnquiryTel_Display;
        public ObservableCollection<SMSTelModel> UsrEnquiryTel_Display {
            get { return __UsrEnquiryTel_Display; }
            set {
                Set(() => UsrEnquiryTel_Display, ref __UsrEnquiryTel_Display, value);
            }
        }

        private DataList<GetCompVIPMembershipClubResult> __VIPMemClubMapping;
        private DataList<GetCompVIPMembershipClubResult> oldVIPMemClubMapping;
        public DataList<GetCompVIPMembershipClubResult> VIPMemClubMapping {
            get { return __VIPMemClubMapping; }
            set {
                Set(() => VIPMemClubMapping, ref __VIPMemClubMapping, value);
            }
        }
        private List<long> DelVIPMemClubMappingLst = new List<long>();
        private ObservableCollection<CompMemberClubMappingModel> __VIPMemClubMapping_Display;
        private ObservableCollection<CompMemberClubMappingModel> oldVIPMemClubMapping_Display;
        public ObservableCollection<CompMemberClubMappingModel> VIPMemClubMapping_Display {
            get { return __VIPMemClubMapping_Display; }
            set {
                Set(() => VIPMemClubMapping_Display, ref __VIPMemClubMapping_Display, value);
            }
        }

        private List<long> DelCompanyCoverageLst = new List<long>();
        private ObservableCollection<GetCompanyCoverageResult> __CompanyCoverage;
        private ObservableCollection<GetCompanyCoverageResult> oldCompanyCoverage;
        public ObservableCollection<GetCompanyCoverageResult> CompanyCoverage {
            get { return __CompanyCoverage; }
            set {
                Set(() => CompanyCoverage, ref __CompanyCoverage, value);
            }
        }

        public List<Share.Models.CountryCodeModel> CountryData { get { return SysInfo.CountryCode; } }
        public List<Option> VIPMemClubLst { get; set; }
        private void OnAddTelCommand() {
            UsrTel_Display.Add(new SMSTelModel() { wDialCode = "86" });

        }

        private void OnDelTelCommand(SMSTelModel item) {
            UsrTel_Display.Remove(item);
            if (item.RowID != null)
                DelUsrTel.Add(item.RowID);
        }

        private void OnAddSMSStaffCommand() {
            UsrSMSStaff_Display.Add(new SMSTelModel() { wDialCode = "86" });
        }

        private void OnDelSMSStaffCommand(SMSTelModel item) {
            UsrSMSStaff_Display.Remove(item);
            if (item.RowID != null)
                DelUsrSMSStaff.Add(item.RowID);
        }

        private void OnAddSMSStaffCageCommand() {
            UsrSMSStaffCage_Display.Add(new SMSTelModel() { wDialCode = "86" });
        }

        private void OnDelSMSStaffCageCommand(SMSTelModel item) {
            UsrSMSStaffCage_Display.Remove(item);
            if (item.RowID != null)
                DelUsrSMSStaffCage.Add(item.RowID);
        }

        private void OnAddEnquiryTelCommand() {
            UsrEnquiryTel_Display.Add(new SMSTelModel() { wDialCode = "86" });
        }

        private void OnAddVIPMemClubMappingCommand() {
            VIPMemClubMapping_Display.Add(new CompMemberClubMappingModel() { wCode = "PAVILION", wCompNo = CompanyResult.wCompNo });
        }
        private void OnAddCompanyCoverageCommand() {

            GetCompanyCoverageResult pInput = new GetCompanyCoverageResult();


            CreatePopup(typeof(CompanyDtlCompanyCoverageView).Module.Name, typeof(CompanyDtlCompanyCoverageView).FullName, FunctionCd, new ModelBase() {
                bActionType = ActionType.INSERT,
                bData = pInput
            }, true, ActionType.INSERT);
        }

        private void OnEditCompanyCoverage(GetCompanyCoverageResult item) {

            GetCompanyCoverageResult pInput = item;

            CreatePopup(typeof(CompanyDtlCompanyCoverageView).Module.Name, typeof(CompanyDtlCompanyCoverageView).FullName, FunctionCd, new ModelBase() {
                bActionType = ActionType.EDIT,
                bData = pInput
            }, true, ActionType.EDIT);
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
            if (pRtnType == PopupResultType.Success) {
                GetCompanyCoverageResult pOutput = (GetCompanyCoverageResult)(pRtn.bData);
                if (pRtn.bActionType == ActionType.INSERT) {
                    // ADD NEW
                    CompanyCoverage.Add(new GetCompanyCoverageResult() {
                        wCompNo = CompanyResult.wCompNo,
                        wLatitude = pOutput.wLatitude,
                        wLongitude = pOutput.wLongitude,
                        wRadius = pOutput.wRadius
                    });
                } else {
                    foreach (GetCompanyCoverageResult model in CompanyCoverage) {
                        if (model.RowID == pOutput.RowID) {
                            //      model.wLatitude = pOutput.wLatitude;
                            // model.wLongitude = pOutput.wLongitude;
                            // model.wRadius = pOutput.wRadius;
                            break;
                        }
                    }

                }
            }
        }

        private void OnDelCompanyCoverage(GetCompanyCoverageResult item) {
            CompanyCoverage.Remove(item);
            if (item.RowID != null)
                DelCompanyCoverageLst.Add(item.RowID);
        }

        private void OnDelEnquiryTelCommand(SMSTelModel item) {
            UsrEnquiryTel_Display.Remove(item);
            if (item.RowID != null)
                DelUsrEnquiryTel.Add(item.RowID);
        }
        private void OnDelVIPMemClubMappingCommand(CompMemberClubMappingModel item) {
            VIPMemClubMapping_Display.Remove(item);
            if (item.RowID != null)
                DelVIPMemClubMappingLst.Add(item.RowID);
        }

        private GetCompany_ByRowIDResult oldCompanyResult;

        private GetCompany_ByRowIDResult _CompanyResult;
        public GetCompany_ByRowIDResult CompanyResult { get { return _CompanyResult; } set { Set(() => CompanyResult, ref _CompanyResult, value); } }

        public List<Option> CurrencyLst {
            get {
                List<Option> _rtn = new List<Option>();

                if (SysInfo.mLookup.Count > 0) {
                    _rtn.AddRange(SysInfo.mLookup.Where(w => w.wType == "CURRCODE" && w.wLang == "CHN_T").Select(s => new Option() { Key = s.wCode, Title = s.wTitle }).ToList());
                }

                return _rtn;
            }
        }

        //Command Function
        public override bool Before_SaveCommand() {
            if (CompanyResult.wCompNo == null || string.IsNullOrEmpty(CompanyResult.wCName)) {
                ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                return false;
            }

            if (CompanyResult.wPitTel_Display != null || !string.IsNullOrEmpty(CompanyResult.wPitTel_Display)) {
                if (!IsPhoneNumber(CompanyResult.wPitTel_Display)) {
                    //msgTelFormatError
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgTelFormatError, Lang.wTel));
                    return false;
                }
            }

            HashSet<string> hashName = new HashSet<string>();
            foreach (GetCompanyCoverageResult model in CompanyCoverage) {

                if (string.IsNullOrWhiteSpace(model.wName)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgInfoFieldInputMissing, string.Concat(Lang.wEffectiveRange, " " + Lang.wName)));
                    return false;
                }

                if (hashName.Contains(model.wName)) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgNameDuplicate, Lang.wEffectiveRange));
                    return false;
                } else {
                    hashName.Add(model.wName);
                }


                if (model.wLatitude > 90 || model.wLatitude < -90) {
                    ShowMessage(DialogType.Caution, Lang.MsgLatitudeError);
                    return false;
                }
                if (model.wLongitude > 180 || model.wLongitude < -180) {
                    ShowMessage(DialogType.Caution, Lang.MsgLongitudeError);
                    return false;
                }
                if (model.wRadius <= 0) {
                    ShowMessage(DialogType.Caution, string.Format(Lang.global_msgErrMinLargerThanMax, Lang.wRadius, 0));
                    return false;
                }
                //MsgLatitudeError
                //MsgLongitudeError
                //global_msgErrMinLargerThanMax

            }

            foreach (SMSTelModel model in UsrTel_Display) {
                if (!IsPhoneNumber(model.wTel)) {
                    //msgTelFormatError
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgTelFormatError, Lang.wTel));
                    return false;
                }
            }

            foreach (SMSTelModel model in UsrSMSStaff_Display) {
                if (!IsPhoneNumber(model.wTel)) {
                    //msgTelFormatError
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgTelFormatError, Lang.wSmsStaff));
                    return false;
                }
            }


            foreach (SMSTelModel model in UsrSMSStaffCage_Display) {
                if (!IsPhoneNumber(model.wTel)) {
                    //msgTelFormatError
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgTelFormatError, Lang.wSmsStaffCage));
                    return false;
                }
            }

            foreach (SMSTelModel model in UsrEnquiryTel_Display) {
                if (!IsPhoneNumber(model.wTel)) {
                    //msgTelFormatError
                    ShowMessage(DialogType.Caution, string.Format(Lang.msgTelFormatError, Lang.wFollowStaffTel));
                    return false;
                }
            }

            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        #region Function
        private async void LoadData() {
            GetCompany_ByRowIDRp _u = await _repository.GetCompany_ByRowId((ParamIn == null) ? -1 : ParamIn.bRowID);
            if (_u.msg == "OK") {
                CompanyResult = _u.wLst;
                oldCompanyResult = JsonConvert.DeserializeObject<GetCompany_ByRowIDResult>(JsonConvert.SerializeObject(_u.wLst));

                string[] splitPitTel = CompanyResult.wPitTel.Split('-');

                if (CompanyResult.wPitTel != "") {
                    if (splitPitTel.Length > 1 && splitPitTel[1] != "") {
                        CompanyResult.wPitDialCode = splitPitTel[0];
                        CompanyResult.wPitTel_Display = splitPitTel[1];
                    } else {
                        CompanyResult.wPitTel_Display = CompanyResult.wPitTel;
                    }
                } else {
                    CompanyResult.wPitDialCode = "853";
                }

                LoadUsrSMSTel_Tel(CompanyResult.wCompNo);
                LoadUsrSMSTel_SMSStaff(CompanyResult.wCompNo);
                LoadUsrSMSTel_SMSStaffCage(CompanyResult.wCompNo);
                LoadUsrSMSTel_EnquiryTel(CompanyResult.wCompNo);
                LoadVIPMemClubMapping(CompanyResult.wCompNo);
                LoadCompanyCoverage(CompanyResult.wCompNo);


                IsDirty = false;
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
            }

        }
        private async void LoadUsrSMSTel_Tel(int pCompNo) {
            GetUsrSMSTel_ByCompNo_ManageRp _rp = await _repository.GetUsrSMSTel_ByCompNo_Manage(new GetUsrSMSTel_ByCompNo_ManageRt() {
                pSMSGrp = MangeTel.GRP_MANAGE_TEL + pCompNo
            });
            if (_rp.msg == "OK") {
                UsrTel = new DataList<GetUsrSMSTel_ByCompNo_ManageResult>(_rp.wLst);

                UsrTel_Display = new ObservableCollection<SMSTelModel>();
                oldUsrTel_Display = new ObservableCollection<SMSTelModel>();

                foreach (var item in UsrTel) {
                    var _DisplayData = UsrTel_Display.Where(q => q.wTel == item.wTel);
                    if (!_DisplayData.Any()) {
                        UsrTel_Display.Add(new SMSTelModel() { wTel = item.wTel, wDialCode = item.wDialCode, RowID = item.RowID });
                        oldUsrTel_Display.Add(new SMSTelModel() { wTel = item.wTel, wDialCode = item.wDialCode, RowID = item.RowID });
                    }

                    //PropertyInfo _propInfo = typeof(SMSTelModel).GetProperty(item.wSMSGrp);

                    //_propInfo.SetValue(_DisplayData.FirstOrDefault(), 'A');
                }
                UsrTel_Display.CollectionChanged += new NotifyCollectionChangedEventHandler(NotifyCollectionChanged);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }

        }

        private async void LoadUsrSMSTel_SMSStaff(int pCompNo) {
            GetUsrSMSTel_ByCompNo_ManageRp _rp = await _repository.GetUsrSMSTel_ByCompNo_Manage(new GetUsrSMSTel_ByCompNo_ManageRt() {
                pSMSGrp = MangeTel.GRP_MANAGE_MARKETING + pCompNo
            });
            if (_rp.msg == "OK") {
                UsrSMSStaff = new DataList<GetUsrSMSTel_ByCompNo_ManageResult>(_rp.wLst);
                oldUsrSMSStaff_Display = new ObservableCollection<SMSTelModel>();
                UsrSMSStaff_Display = new ObservableCollection<SMSTelModel>();

                foreach (var item in UsrSMSStaff) {
                    var _DisplayData = UsrSMSStaff_Display.Where(q => q.wTel == item.wTel);
                    if (!_DisplayData.Any()) {

                        UsrSMSStaff_Display.Add(new SMSTelModel() { wTel = item.wTel, wDialCode = item.wDialCode, RowID = item.RowID });
                        oldUsrSMSStaff_Display.Add(new SMSTelModel() { wTel = item.wTel, wDialCode = item.wDialCode, RowID = item.RowID });
                    }

                    //PropertyInfo _propInfo = typeof(SMSTelModel).GetProperty(item.wSMSGrp);

                    //_propInfo.SetValue(_DisplayData.FirstOrDefault(), 'A');
                }
                UsrSMSStaff_Display.CollectionChanged += new NotifyCollectionChangedEventHandler(NotifyCollectionChanged);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }
        }

        private async void LoadUsrSMSTel_SMSStaffCage(int pCompNo) {
            GetUsrSMSTel_ByCompNo_ManageRp _rpStaffCage = await _repository.GetUsrSMSTel_ByCompNo_Manage(new GetUsrSMSTel_ByCompNo_ManageRt() {
                pSMSGrp = MangeTel.GRP_MANAGE_CAGESTAFF + pCompNo
            });
            if (_rpStaffCage.msg == "OK") {
                UsrSMSStaffCage = new DataList<GetUsrSMSTel_ByCompNo_ManageResult>(_rpStaffCage.wLst);

                UsrSMSStaffCage_Display = new ObservableCollection<SMSTelModel>();
                oldUsrSMSStaffCage_Display = new ObservableCollection<SMSTelModel>();

                foreach (var item in UsrSMSStaffCage) {
                    var _DisplayData = UsrSMSStaffCage_Display.Where(q => q.wTel == item.wTel);
                    if (!_DisplayData.Any()) {
                        UsrSMSStaffCage_Display.Add(new SMSTelModel() { wTel = item.wTel, wDialCode = item.wDialCode, RowID = item.RowID });
                        oldUsrSMSStaffCage_Display.Add(new SMSTelModel() { wTel = item.wTel, wDialCode = item.wDialCode, RowID = item.RowID });
                    }

                    //PropertyInfo _propInfo = typeof(SMSTelModel).GetProperty(item.wSMSGrp);

                    //_propInfo.SetValue(_DisplayData.FirstOrDefault(), 'A');
                }
                UsrSMSStaffCage_Display.CollectionChanged += new NotifyCollectionChangedEventHandler(NotifyCollectionChanged);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rpStaffCage.msg);
            }
        }

        private async void LoadUsrSMSTel_EnquiryTel(int pCompNo) {
            GetUsrSMSTel_ByCompNo_ManageRp _rpStaffCage = await _repository.GetUsrSMSTel_ByCompNo_Manage(new GetUsrSMSTel_ByCompNo_ManageRt() {
                pSMSGrp = MangeTel.GRP_MANAGE_ENQUIRYTEL + pCompNo
            });
            if (_rpStaffCage.msg == "OK") {
                UsrEnquiryTel = new DataList<GetUsrSMSTel_ByCompNo_ManageResult>(_rpStaffCage.wLst);

                UsrEnquiryTel_Display = new ObservableCollection<SMSTelModel>();
                oldUsrEnquiryTel_Display = new ObservableCollection<SMSTelModel>();

                foreach (var item in UsrEnquiryTel) {
                    var _DisplayData = UsrEnquiryTel_Display.Where(q => q.wTel == item.wTel);
                    if (!_DisplayData.Any()) {
                        UsrEnquiryTel_Display.Add(new SMSTelModel() { wTel = item.wTel, wDialCode = item.wDialCode, RowID = item.RowID });
                        oldUsrEnquiryTel_Display.Add(new SMSTelModel() { wTel = item.wTel, wDialCode = item.wDialCode, RowID = item.RowID });

                    }

                    //PropertyInfo _propInfo = typeof(SMSTelModel).GetProperty(item.wSMSGrp);

                    //_propInfo.SetValue(_DisplayData.FirstOrDefault(), 'A');
                }
                UsrEnquiryTel_Display.CollectionChanged += new NotifyCollectionChangedEventHandler(NotifyCollectionChanged);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rpStaffCage.msg);
            }
        }

        private async void LoadVIPMemClubMapping(int pCode) {
            GetCompVIPMembershipClubRp _rp = await _repository.GetCompVIPMembershipClub(new GetCompVIPMembershipClubRt() {
                pCompNo = pCode
            });
            if (_rp.msg == "OK") {
                VIPMemClubMapping = new DataList<GetCompVIPMembershipClubResult>(_rp.wLst);
                VIPMemClubMapping_Display = new ObservableCollection<CompMemberClubMappingModel>();
                oldVIPMemClubMapping_Display = new ObservableCollection<CompMemberClubMappingModel>();

                foreach (var item in VIPMemClubMapping) {
                    VIPMemClubMapping_Display.Add(new CompMemberClubMappingModel() { wCode = item.wCode, wCompNo = item.wCompNo, RowID = item.RowID });
                    oldVIPMemClubMapping_Display.Add(new CompMemberClubMappingModel() { wCode = item.wCode, wCompNo = item.wCompNo, RowID = item.RowID });

                }
                VIPMemClubMapping_Display.CollectionChanged += new NotifyCollectionChangedEventHandler(NotifyCollectionChanged);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }
        }

        private async void LoadCompanyCoverage(int pCode) {
            GetCompanyCoverageLstRp _rp = await _repository.GetCompanyCoverageLst(new GetCompanyCoverageLstRt() {
                pCompNo = pCode,
                pStatus = 'A'
            });
            if (_rp.msg == "OK") {
                // VIPMemClubMapping = new DataList<GetCompVIPMembershipClubResult>(_rp.wLst);

                CompanyCoverage = new ObservableCollection<GetCompanyCoverageResult>();
                oldCompanyCoverage = new ObservableCollection<GetCompanyCoverageResult>();

                foreach (var item in _rp.wLst) {
                    CompanyCoverage.Add(new GetCompanyCoverageResult() {
                        RowID = item.RowID,
                        wCompNo = item.wCompNo,
                        wLatitude = item.wLatitude,
                        wLongitude = item.wLongitude,
                        wName = item.wName,
                        wRadius = item.wRadius,
                        wStatus = item.wStatus
                    });

                    oldCompanyCoverage.Add(new GetCompanyCoverageResult() {
                        RowID = item.RowID,
                        wCompNo = item.wCompNo,
                        wLatitude = item.wLatitude,
                        wLongitude = item.wLongitude,
                        wName = item.wName,
                        wRadius = item.wRadius,
                        wStatus = item.wStatus
                    });

                }
                CompanyCoverage.CollectionChanged += new NotifyCollectionChangedEventHandler(NotifyCollectionChanged);
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
            }
        }

        private bool ChkMembershipClub() {
            bool result = true;
            if (VIPMemClubMapping_Display.Select(x => x.wCode).Count() != VIPMemClubMapping_Display.Select(x => x.wCode).Distinct().Count()) {
                ShowMessage(DialogType.Error, Lang.txtMsgInfoDuplicate_MembershipClub);
                result = false;
            }
            return result;
        }

        private async void SaveData() {
            if (!ChkMembershipClub())
                return;
            CompanyResult.wUpdBy = base.UpdateUserRid ?? 0;
            string _wTel = "";
            string _wPitTel = "";
            string _wSMSStaff = "";
            string _wSMSStaffCage = "";
            SetUsrSMSTelRt pRt = new SetUsrSMSTelRt();
            List<GetUsrSMSTel_ByCompNo_ManageResult> tmpData = new List<GetUsrSMSTel_ByCompNo_ManageResult>();
            SetCompVIPMembershipClubRt pMemClubRt = new SetCompVIPMembershipClubRt();
            List<GetCompVIPMembershipClubResult> tmpMemClubData = new List<GetCompVIPMembershipClubResult>();
            SetCompanyCoverageRt pCompanyCoverageRt = new SetCompanyCoverageRt();
            List<GetCompanyCoverageResult> tmpCompanyCoverageData = new List<GetCompanyCoverageResult>();

            //pRt.pData
            foreach (SMSTelModel model in UsrTel_Display) {
                _wTel += (string.IsNullOrEmpty(_wTel) ? "+" : ",+") + model.wDialCode + "-" + model.wTel;
                if (model.RowID == null || model.RowID == 0) {
                    tmpData.Add(new GetUsrSMSTel_ByCompNo_ManageResult() { RowID = 0, wDialCode = model.wDialCode, wTel = model.wTel, wType = MangeTel.Type, wSMSGrp = MangeTel.GRP_MANAGE_TEL + CompanyResult.wCompNo, RecordState = "I" });
                } else {
                    tmpData.Add(new GetUsrSMSTel_ByCompNo_ManageResult() { RowID = model.RowID, wDialCode = model.wDialCode, wTel = model.wTel, wType = MangeTel.Type, wSMSGrp = MangeTel.GRP_MANAGE_TEL + CompanyResult.wCompNo, RecordState = "U" });
                }
            }
            foreach (long id in DelUsrTel) {
                tmpData.Add(new GetUsrSMSTel_ByCompNo_ManageResult() { RowID = id, wType = MangeTel.Type, wSMSGrp = MangeTel.GRP_MANAGE_TEL + CompanyResult.wCompNo, RecordState = "D" });
            }

            foreach (SMSTelModel model in UsrSMSStaff_Display) {
                _wSMSStaff += (string.IsNullOrEmpty(_wSMSStaff) ? "+" : ",+") + model.wDialCode + "-" + model.wTel;
                if (model.RowID == null || model.RowID == 0) {
                    tmpData.Add(new GetUsrSMSTel_ByCompNo_ManageResult() { RowID = 0, wDialCode = model.wDialCode, wTel = model.wTel, wType = MangeTel.Type, wSMSGrp = MangeTel.GRP_MANAGE_MARKETING + CompanyResult.wCompNo, RecordState = "I" });
                } else {
                    tmpData.Add(new GetUsrSMSTel_ByCompNo_ManageResult() { RowID = model.RowID, wDialCode = model.wDialCode, wTel = model.wTel, wType = MangeTel.Type, wSMSGrp = MangeTel.GRP_MANAGE_MARKETING + CompanyResult.wCompNo, RecordState = "U" });
                }
            }
            foreach (long id in DelUsrSMSStaff) {
                tmpData.Add(new GetUsrSMSTel_ByCompNo_ManageResult() { RowID = id, wType = MangeTel.Type, wSMSGrp = MangeTel.GRP_MANAGE_MARKETING + CompanyResult.wCompNo, RecordState = "D" });
            }

            foreach (SMSTelModel model in UsrSMSStaffCage_Display) {
                _wSMSStaffCage += (string.IsNullOrEmpty(_wSMSStaffCage) ? "+" : ",+") + model.wDialCode + "-" + model.wTel;
                if (model.RowID == null || model.RowID == 0) {
                    tmpData.Add(new GetUsrSMSTel_ByCompNo_ManageResult() { RowID = 0, wDialCode = model.wDialCode, wTel = model.wTel, wType = MangeTel.Type, wSMSGrp = MangeTel.GRP_MANAGE_CAGESTAFF + CompanyResult.wCompNo, RecordState = "I" });
                } else {
                    tmpData.Add(new GetUsrSMSTel_ByCompNo_ManageResult() { RowID = model.RowID, wDialCode = model.wDialCode, wTel = model.wTel, wType = MangeTel.Type, wSMSGrp = MangeTel.GRP_MANAGE_CAGESTAFF + CompanyResult.wCompNo, RecordState = "U" });
                }
            }
            foreach (long id in DelUsrSMSStaffCage) {
                tmpData.Add(new GetUsrSMSTel_ByCompNo_ManageResult() { RowID = id, wType = MangeTel.Type, wSMSGrp = MangeTel.GRP_MANAGE_CAGESTAFF + CompanyResult.wCompNo, RecordState = "D" });
            }

            foreach (SMSTelModel model in UsrEnquiryTel_Display) {
                if (model.RowID == null || model.RowID == 0) {
                    tmpData.Add(new GetUsrSMSTel_ByCompNo_ManageResult() { RowID = 0, wDialCode = model.wDialCode, wTel = model.wTel, wType = MangeTel.Type, wSMSGrp = MangeTel.GRP_MANAGE_ENQUIRYTEL + CompanyResult.wCompNo, RecordState = "I" });
                } else {
                    tmpData.Add(new GetUsrSMSTel_ByCompNo_ManageResult() { RowID = model.RowID, wDialCode = model.wDialCode, wTel = model.wTel, wType = MangeTel.Type, wSMSGrp = MangeTel.GRP_MANAGE_ENQUIRYTEL + CompanyResult.wCompNo, RecordState = "U" });
                }
            }
            foreach (long id in DelUsrEnquiryTel) {
                tmpData.Add(new GetUsrSMSTel_ByCompNo_ManageResult() { RowID = id, wType = MangeTel.Type, wSMSGrp = MangeTel.GRP_MANAGE_ENQUIRYTEL + CompanyResult.wCompNo, RecordState = "D" });
            }
            foreach (CompMemberClubMappingModel model in VIPMemClubMapping_Display) {
                if (model.RowID == null || model.RowID == 0) {
                    tmpMemClubData.Add(new GetCompVIPMembershipClubResult() { RowID = 0, wUpdBy = base.UpdateUserRid ?? 0, wCode = model.wCode, wCompNo = model.wCompNo, RecordState = "I" });
                } else {
                    tmpMemClubData.Add(new GetCompVIPMembershipClubResult() { RowID = model.RowID, wCode = model.wCode, wCompNo = model.wCompNo, RecordState = "U" });
                }
            }
            foreach (long id in DelVIPMemClubMappingLst) {
                tmpMemClubData.Add(new GetCompVIPMembershipClubResult() { RowID = id, RecordState = "D" });
            }

            foreach (GetCompanyCoverageResult model in CompanyCoverage) {
                if (model.RowID == null || model.RowID == 0) {
                    tmpCompanyCoverageData.Add(new GetCompanyCoverageResult() { RowID = 0, wCompNo = model.wCompNo, wName = model.wName, wLatitude = model.wLatitude, wLongitude = model.wLongitude, wRadius = model.wRadius, wStatus = 'A', wUpdBy = CompanyResult.wUpdBy ?? 0, RecordState = "I" });
                } else {
                    tmpCompanyCoverageData.Add(new GetCompanyCoverageResult() { RowID = model.RowID, wCompNo = model.wCompNo, wName = model.wName, wLatitude = model.wLatitude, wLongitude = model.wLongitude, wRadius = model.wRadius, wStatus = 'A', wUpdBy = CompanyResult.wUpdBy ?? 0, RecordState = "U" });
                }
            }
            foreach (long id in DelCompanyCoverageLst) {
                tmpCompanyCoverageData.Add(new GetCompanyCoverageResult() { RowID = id, wStatus = 'T', RecordState = "D" });
            }

            if (string.IsNullOrEmpty(CompanyResult.wPitTel_Display)) {
                _wPitTel = "";
            } else if (CompanyResult.wPitDialCode.Contains("+")) {
                _wPitTel = CompanyResult.wPitDialCode + $"-" + CompanyResult.wPitTel_Display;
            } else {
                _wPitTel = "+" + CompanyResult.wPitDialCode + $"-" + CompanyResult.wPitTel_Display;
            }

            CompanyResult.wTel = _wTel;
            CompanyResult.wPitTel = _wPitTel;
            CompanyResult.wSmsStaff = _wSMSStaff;
            CompanyResult.wSmsStaffCage = _wSMSStaffCage;
            string _rtn = await _repository.SetCompany(new List<GetCompany_ByRowIDResult>() { CompanyResult });
            if (_rtn == "OK") {
                pRt.pData = tmpData.ToArray();
                pRt.bMainCompNo = LoginInfo.wCompMainNo;
                _rtn = await _repository.SetUsrSMSTel(pRt);
                if (_rtn == "OK") {
                    pMemClubRt.pData = tmpMemClubData.ToArray();
                    pMemClubRt.bMainCompNo = LoginInfo.wCompMainNo;
                    _rtn = await _repository.SetCompVIPMembershipClub(pMemClubRt);
                    if (_rtn == "OK") {
                        pCompanyCoverageRt.pData = tmpCompanyCoverageData.ToArray();

                        _rtn = (await _repository.SetCompanyCoverage(pCompanyCoverageRt)).msg;
                        if (_rtn == "OK") {
                            ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                            base.Run_CloseCommand();
                        } else {
                            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
                        }
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
                    }

                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rtn);
            }
        }

        public bool IsPhoneNumber(string number) {
            //Check the input phone number is all number 

            foreach (char c in number) {
                if (c < '0' || c > '9')
                    return false;
            }

            return true;

        }


        public override bool Before_CloseCommand() {
            if (!IsDirty || oldCompanyResult != null) {
                if (oldCompanyResult.wCompNo != CompanyResult.wCompNo || oldCompanyResult.wShortName != CompanyResult.wShortName ||
                    oldCompanyResult.wCName != CompanyResult.wCName || oldCompanyResult.wEName != CompanyResult.wEName ||
                    oldCompanyResult.wRoomId != CompanyResult.wRoomId || oldCompanyResult.wEmail != CompanyResult.wEmail ||
                    oldCompanyResult.wCurrCode != CompanyResult.wCurrCode || oldCompanyResult.wStatus != CompanyResult.wStatus) {
                    IsDirty = true;
                }
            }
            if (!IsDirty) {
                for (int i = 0; i < UsrTel_Display.Count; i++) {
                    if (UsrTel_Display[i].wTel != oldUsrTel_Display[i].wTel || UsrTel_Display[i].wDialCode != oldUsrTel_Display[i].wDialCode) {
                        IsDirty = true;
                        break;
                    }

                }
            }

            if (!IsDirty) {
                for (int i = 0; i < UsrSMSStaff_Display.Count; i++) {
                    if (UsrSMSStaff_Display[i].wTel != oldUsrSMSStaff_Display[i].wTel || UsrSMSStaff_Display[i].wDialCode != oldUsrSMSStaff_Display[i].wDialCode) {
                        IsDirty = true;
                        break;
                    }

                }
            }

            if (!IsDirty) {
                for (int i = 0; i < UsrSMSStaffCage_Display.Count; i++) {
                    if (UsrSMSStaffCage_Display[i].wTel != oldUsrSMSStaffCage_Display[i].wTel || UsrSMSStaffCage_Display[i].wDialCode != oldUsrSMSStaffCage_Display[i].wDialCode) {
                        IsDirty = true;
                        break;
                    }

                }
            }

            if (!IsDirty) {
                for (int i = 0; i < UsrEnquiryTel_Display.Count; i++) {
                    if (UsrEnquiryTel_Display[i].wTel != oldUsrEnquiryTel_Display[i].wTel || UsrEnquiryTel_Display[i].wDialCode != oldUsrEnquiryTel_Display[i].wDialCode) {
                        IsDirty = true;
                        break;
                    }

                }
            }

            if (!IsDirty) {
                for (int i = 0; i < VIPMemClubMapping_Display.Count; i++) {
                    if (VIPMemClubMapping_Display[i].wCode != oldVIPMemClubMapping_Display[i].wCode) {
                        IsDirty = true;
                        break;
                    }

                }
            }

            if (!IsDirty) {
                for (int i = 0; i < CompanyCoverage.Count; i++) {
                    if (CompanyCoverage[i].wName != oldCompanyCoverage[i].wName || CompanyCoverage[i].wRadius != oldCompanyCoverage[i].wRadius ||
                        CompanyCoverage[i].wLatitude != oldCompanyCoverage[i].wLatitude || CompanyCoverage[i].wLongitude != oldCompanyCoverage[i].wLongitude) {
                        IsDirty = true;
                        break;
                    }

                }
            }


            if (!base.Before_CloseCommand()) {
                Run_Base_Command(CommandLst.SaveCommand);
                return false;
            } else
                return true;
        }

        #endregion

    }
}