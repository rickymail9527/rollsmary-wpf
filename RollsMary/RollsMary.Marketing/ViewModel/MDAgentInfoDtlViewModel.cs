using DevExpress.Mvvm.Native;
using GalaSoft.MvvmLight.Command;
using Microsoft.Win32;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Marketing.MarketingService;
using RollsMary.Marketing.Service;
using RollsMary.Marketing.View.Popup;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper;
using RollsMary.Share.Helper.Converters;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.IO;
using System.Linq;
using System.Windows;
using System.Windows.Input;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace RollsMary.Marketing.ViewModel {
    public class MDAgentInfoDtlViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            //if (_UcDepartmentVM != null) {
            //    _UcDepartmentVM.PropertyChanged -= UcDepartmentVM_PropertyChanged;
            //    _UcDepartmentVM.Cleanup();
            //}

            //if (_UcTeamMemberVM != null) {
            //    _UcTeamMemberVM.PropertyChanged -= UcTeamMemberVM_PropertyChanged;
            //    _UcTeamMemberVM.Cleanup();
            //}

            //if (_UcFollowDateVM != null) {

            //    _UcFollowDateVM.Cleanup();
            //}
            if (__ucAgentVM != null) {
                __ucAgentVM.PropertyChanged -= __ucAgentVM_PropertyChanged;
                __ucAgentVM.Cleanup();
            }

            if (_ucPhotoVM != null) {

                _ucPhotoVM.Cleanup();
            }

            if (__UcNationVM != null) {

                __UcNationVM.Cleanup();
            }

            if (__UcNationFixedAddressVM != null) {

                __UcNationFixedAddressVM.Cleanup();
            }

            if (_CustCharaLst != null) {

                _CustCharaLst.Cleanup();
            }

            if (__UcTelInputVM != null) {

                __UcTelInputVM.Cleanup();
            }

            if (__UcUrgentTelInputVM != null) {

                __UcUrgentTelInputVM.Cleanup();
            }
            if (__UcNationCompVM != null) {

                __UcNationCompVM.Cleanup();
            }

            if (_CustCharaLst != null) {

                _CustCharaLst.Cleanup();
            }

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<MDAgentFollowMovementDtlViewModel>(TypeKey);
        }

        private IMarketingRepository _repository;
        private char _ActionType = 'I';

        public MDAgentInfoDtlViewModel(IMarketingRepository pRepository) {
            _repository = pRepository;
            DeleteAgentDocCommand = new RelayCommand<GetDocumentByRefRidResult>(OnDeleteAgentDocCommand);
            AddNewAgentDocCommand = new RelayCommand(OnAddNewAgentDocCommand);
        }


        #region "getters and setters"
        public List<Share.Models.CountryCodeModel> CountryData { get { return SysInfo.CountryCode; } }
        public List<Option> RelationLst {
            get {
                return RelationOptLst.Options;
            }
        }

        public List<Option> YearLstResult {
            get {
                return YearLst.Options;
            }
        }

        public List<Option> MonthLstResult {
            get {
                return MonthLst.Options;
            }
        }
        private List<Option> _TeamFollowStaff = new List<Option>();
        public List<Option> TeamFollowStaff {
            get {
                return _TeamFollowStaff;
            }
            set { Set(() => TeamFollowStaff, ref _TeamFollowStaff, value); }
        }


        private List<Share.Models.Option> _MDCompLst = new List<Share.Models.Option>();
        public List<Share.Models.Option> MDCompLst {
            get {

                return _MDCompLst;
            }
            set { Set(() => MDCompLst, ref _MDCompLst, value); }
        }

        private string _Recomm;
        public string Recomm {
            get {

                return _Recomm;
            }
            set { Set(() => Recomm, ref _Recomm, value); }
        }
        private long _RecommID;
        public long RecommID {
            get {

                return _RecommID;
            }
            set { Set(() => RecommID, ref _RecommID, value); }
        }

        private string _UrgentDialCode;
        public string UrgentDialCode {
            get {

                return _UrgentDialCode;
            }
            set { Set(() => UrgentDialCode, ref _UrgentDialCode, value); }
        }

        private string _CompDialCode;
        public string CompDialCode {
            get {

                return _CompDialCode;
            }
            set { Set(() => CompDialCode, ref _CompDialCode, value); }
        }

        private string _AgentDialCode;
        public string AgentDialCode {
            get {

                return _AgentDialCode;
            }
            set { Set(() => AgentDialCode, ref _AgentDialCode, value); }
        }

        private string _ViewModelTitle;
        public string ViewModelTitle {
            get {

                return _ViewModelTitle;
            }
            set { Set(() => ViewModelTitle, ref _ViewModelTitle, value); }
        }

        private string _wFundSourceRemark;
        public string wFundSourceRemark {
            get {

                return _wFundSourceRemark;
            }
            set { Set(() => wFundSourceRemark, ref _wFundSourceRemark, value); }
        }

        private Visibility _ShowAgentContact = Visibility.Collapsed;
        public Visibility ShowAgentContact {
            get {

                return _ShowAgentContact;
            }
            set { Set(() => ShowAgentContact, ref _ShowAgentContact, value); }
        }

        private Visibility _ShowIDContact = Visibility.Visible;
        public Visibility ShowIDContact {
            get {

                return _ShowIDContact;
            }
            set { Set(() => ShowIDContact, ref _ShowIDContact, value); }
        }

        private Visibility _ShowAgentPhoto = Visibility.Collapsed;
        public Visibility ShowAgentPhoto {
            get {

                return _ShowAgentPhoto;
            }
            set { Set(() => ShowAgentPhoto, ref _ShowAgentPhoto, value); }
        }

        private Visibility _ShowIDPhoto = Visibility.Visible;
        public Visibility ShowIDPhoto {
            get {

                return _ShowIDPhoto;
            }
            set { Set(() => ShowIDPhoto, ref _ShowIDPhoto, value); }
        }

        private Visibility _ShowLoyaltyRating = Visibility.Visible;
        public Visibility ShowLoyaltyRating {
            get {

                return _ShowLoyaltyRating;
            }
            set { Set(() => ShowLoyaltyRating, ref _ShowLoyaltyRating, value); }
        }

        private UcPhotoViewModel __ucAgentPhotoVM;

        public UcPhotoViewModel UcAgentPhotoVM {
            get {
                if (__ucAgentPhotoVM == null) {
                    __ucAgentPhotoVM = new UcPhotoViewModel(Lang.txtUploadPhoto, FileCategory.AGENT.ToString(), "mAgent", null, FileType.PHOTO.ToString(), false);
                    __ucAgentPhotoVM.borderThickness = 0;
                    __ucAgentPhotoVM.IsUseWaterMark = true;
                    __ucAgentPhotoVM.IsShowDefaultPhoto = true;
                }
                return __ucAgentPhotoVM;
            }
        }

        #region MD跟進人
        //private UcDepartmentViewModel _UcDepartmentVM;
        //public UcDepartmentViewModel UcDepartmentVM {
        //    get {
        //        //Load when using control
        //        if (_UcDepartmentVM == null) {
        //            _UcDepartmentVM = new UcDepartmentViewModel();
        //            _UcDepartmentVM.PropertyChanged += UcDepartmentVM_PropertyChanged;
        //        }
        //        return _UcDepartmentVM;
        //    }
        //}

        //private UcDepartmentViewModel _UcTeamMemberVM;
        //public UcDepartmentViewModel UcTeamMemberVM {
        //    get {
        //        //Load when using control
        //        if (_UcTeamMemberVM == null) {
        //            _UcTeamMemberVM = new UcDepartmentViewModel();
        //            _UcTeamMemberVM.PropertyChanged += UcTeamMemberVM_PropertyChanged;
        //        }
        //        return _UcTeamMemberVM;
        //    }
        //}

        //private UcDateViewModel _UcFollowDateVM;
        //public UcDateViewModel UcFollowDateVM {
        //    get {
        //        //Load when using control
        //        if (_UcFollowDateVM == null) {
        //            _UcFollowDateVM = new UcDateViewModel();
        //            _UcFollowDateVM.IsShowYear = false;
        //            _UcFollowDateVM.IsShowYearMth = false;
        //            _UcFollowDateVM.IsShowDateText = false;
        //            _UcFollowDateVM.IsShowDate = true;
        //            _UcFollowDateVM.IsShowTime = false;
        //        }
        //        return _UcFollowDateVM;
        //    }
        //    set {
        //        Set(() => UcFollowDateVM, ref _UcFollowDateVM, value);


        //    }
        //}

        //private string _FollowUsrId;
        //public string FollowUsrId {
        //    get { return _FollowUsrId; }
        //    set {
        //        Set(() => FollowUsrId, ref _FollowUsrId, value);
        //    }
        //}

        //private string _FollowTitle;
        //public string FollowTitle {
        //    get { return _FollowTitle; }
        //    set {
        //        Set(() => FollowTitle, ref _FollowTitle, value);
        //    }
        //}

        //private string _FollowTel;
        //public string FollowTel {
        //    get { return _FollowTel; }
        //    set {
        //        Set(() => FollowTel, ref _FollowTel, value);
        //    }
        //}

        private bool _IsEnableGetAgentMDInfo;

        public bool IsEnableGetAgentMDInfo {
            get { return _IsEnableGetAgentMDInfo; }
            set {
                Set(() => IsEnableGetAgentMDInfo, ref _IsEnableGetAgentMDInfo, value);
            }
        }
        #endregion

        //戶口貸款文件
        #region 戶口貸款文件
        private bool __IsDocBusy;

        public bool IsDocBusy {
            get { return __IsDocBusy; }
            set { Set(() => IsDocBusy, ref __IsDocBusy, value); }
        }

        private DataList<GetDocumentByRefRidResult> __agentMDDocList = new DataList<GetDocumentByRefRidResult>();
        public DataList<GetDocumentByRefRidResult> AgentMDDocList {
            get {
                DataList<GetDocumentByRefRidResult> _lst;
                _lst = new DataList<GetDocumentByRefRidResult>(__agentMDDocList);
                return _lst;
            }
            private set {
                Set(() => AgentMDDocList, ref __agentMDDocList, value);
            }
        }

        private GetDocumentByRefRidResult __SelectedAgentDoc = new GetDocumentByRefRidResult();
        public GetDocumentByRefRidResult SelectedAgentDoc {
            get {

                return __SelectedAgentDoc;
            }
            set {
                Set(() => SelectedAgentDoc, ref __SelectedAgentDoc, value);
            }
        }



        private ICommand _downLoadAgentDocCommand;

        public ICommand DownLoadAgentDocCommand {
            get {
                if (_downLoadAgentDocCommand == null) {
                    _downLoadAgentDocCommand = new RelayCommand<GetDocumentByRefRidResult>((param) => OnDownLoadAgentDocCommand(param));
                }
                return _downLoadAgentDocCommand;
            }
        }

        public RelayCommand<GetDocumentByRefRidResult> DeleteAgentDocCommand { get; private set; }

        public RelayCommand AddNewAgentDocCommand { get; private set; }
        #endregion

        #region 第一部分：申請目的
        //private List<Share.Models.Option> _ApplyOption1Lst = new List<Share.Models.Option>();
        //public List<Share.Models.Option> ApplyOption1Lst {
        //    get {
        //        if (_ApplyOption1Lst.Count == 0)
        //            _ApplyOption1Lst = Share.Global.OptionLst.MDApplyOptLst.Options;
        //        return _ApplyOption1Lst;
        //    }
        //    set { Set(() => ApplyOption1Lst, ref _ApplyOption1Lst, value); }
        //}

        //private List<Share.Models.Option> _ApplyOption2Lst = new List<Share.Models.Option>();
        //public List<Share.Models.Option> ApplyOption2Lst {
        //    get {
        //        if (_ApplyOption2Lst.Count == 0)
        //            _ApplyOption2Lst = Share.Global.OptionLst.MDApplyOptLst.Options;
        //        return _ApplyOption2Lst;
        //    }
        //    set { Set(() => ApplyOption2Lst, ref _ApplyOption2Lst, value); }
        //}

        //private List<Share.Models.Option> _ApplyOption3Lst = new List<Share.Models.Option>();
        //public List<Share.Models.Option> ApplyOption3Lst {
        //    get {
        //        if (_ApplyOption3Lst.Count == 0)
        //            _ApplyOption3Lst = Share.Global.OptionLst.MDApplyOptLst.Options;
        //        return _ApplyOption3Lst;
        //    }
        //    set { Set(() => ApplyOption3Lst, ref _ApplyOption3Lst, value); }
        //}

        //private List<Share.Models.Option> _ApplyOption4Lst = new List<Share.Models.Option>();
        //public List<Share.Models.Option> ApplyOption4Lst {
        //    get {
        //        if (_ApplyOption4Lst.Count == 0)
        //            _ApplyOption4Lst = Share.Global.OptionLst.MDApplyOptLst.Options;
        //        return _ApplyOption4Lst;
        //    }
        //    set { Set(() => ApplyOption4Lst, ref _ApplyOption4Lst, value); }
        //}

        //private List<Share.Models.Option> _ApplyOption5Lst = new List<Share.Models.Option>();
        //public List<Share.Models.Option> ApplyOption5Lst {
        //    get {
        //        if (_ApplyOption5Lst.Count == 0)
        //            _ApplyOption5Lst = Share.Global.OptionLst.MDApplyOptLst.Options;
        //        return _ApplyOption5Lst;
        //    }
        //    set { Set(() => ApplyOption5Lst, ref _ApplyOption5Lst, value); }
        //}

        //private List<Share.Models.Option> _ApplyOption6Lst = new List<Share.Models.Option>();
        //public List<Share.Models.Option> ApplyOption6Lst {
        //    get {
        //        if (_ApplyOption6Lst.Count == 0)
        //            _ApplyOption6Lst = Share.Global.OptionLst.MDApplyOptLst.Options;
        //        return _ApplyOption6Lst;
        //    }
        //    set { Set(() => ApplyOption6Lst, ref _ApplyOption6Lst, value); }
        //}

        //private string _Apply1 = "";
        //public string Apply1 {
        //    get { return _Apply1; }
        //    set {
        //        Set(() => Apply1, ref _Apply1, value);
        //    }
        //}

        //private string _Apply2 = "";
        //public string Apply2 {
        //    get { return _Apply2; }
        //    set {
        //        Set(() => Apply2, ref _Apply2, value);
        //    }
        //}
        //private string _Apply3 = "";
        //public string Apply3 {
        //    get { return _Apply3; }
        //    set {
        //        Set(() => Apply3, ref _Apply3, value);
        //    }
        //}
        //private string _Apply4 = "";
        //public string Apply4 {
        //    get { return _Apply4; }
        //    set {
        //        Set(() => Apply4, ref _Apply4, value);
        //    }
        //}
        //private string _Apply5 = "";
        //public string Apply5 {
        //    get { return _Apply5; }
        //    set {
        //        Set(() => Apply5, ref _Apply5, value);
        //    }
        //}
        //private string _Apply6 = "";
        //public string Apply6 {
        //    get { return _Apply6; }
        //    set {
        //        Set(() => Apply6, ref _Apply6, value);
        //    }
        //}
        //private GetEAgentMDOtherInfoResult _Apply1Rst;

        //public GetEAgentMDOtherInfoResult Apply1Rst {
        //    get {
        //        if (_Apply1Rst == null) {
        //            _Apply1Rst = new GetEAgentMDOtherInfoResult() {

        //                RecordState = "I",
        //                wSeq = 1,
        //                RowID = 0,
        //                wCategory = "APPLY",
        //                wStartDateTime = DateTime.Now,
        //                wEndDateTime = DateTime.Now,
        //                wFromYear = DateTime.Now.Year.ToString(),
        //                wFromMonth = DateTime.Now.Month.ToString().Length == 1 ? "0" + DateTime.Now.Month.ToString() : DateTime.Now.Month.ToString(),
        //                wToYear = DateTime.Now.Year.ToString(),
        //                wToMonth = DateTime.Now.Month.ToString().Length == 1 ? "0" + DateTime.Now.Month.ToString() : DateTime.Now.Month.ToString(),
        //                wCreditDate = DateTime.Now,
        //                wCreditItem = "",
        //                wDetailRemark = "",
        //                wCurrCode = "",
        //                wCreditAmt = 0,
        //                wRefRID = 0,
        //                wOperateTopAmt = 0,
        //                wOperateAvgAmt = 0,
        //                wDetailValue = "",
        //                wCreditDay = 0,
        //                wAgentCode = "",
        //                wFollowBy = 0,
        //                wOutstandingAmt = 0,
        //                wRollingYearAmt = 0,
        //                wOtherComp = ""

        //            };

        //        }
        //        return _Apply1Rst;
        //    }
        //    set {

        //        Set(() => Apply1Rst, ref _Apply1Rst, value);


        //    }
        //}

        //private GetEAgentMDOtherInfoResult _Apply2Rst;

        //public GetEAgentMDOtherInfoResult Apply2Rst {
        //    get {
        //        if (_Apply2Rst == null) {
        //            _Apply2Rst = new GetEAgentMDOtherInfoResult() {

        //                RecordState = "I",
        //                wSeq = 2,
        //                RowID = 0,
        //                wCategory = "APPLY",
        //                wStartDateTime = DateTime.Now,
        //                wEndDateTime = DateTime.Now,
        //                wFromYear = DateTime.Now.Year.ToString(),
        //                wFromMonth = DateTime.Now.Month.ToString().Length == 1 ? "0" + DateTime.Now.Month.ToString() : DateTime.Now.Month.ToString(),
        //                wToYear = DateTime.Now.Year.ToString(),
        //                wToMonth = DateTime.Now.Month.ToString().Length == 1 ? "0" + DateTime.Now.Month.ToString() : DateTime.Now.Month.ToString(),
        //                wCreditDate = DateTime.Now,
        //                wCreditItem = "",
        //                wDetailRemark = "",
        //                wCurrCode = "",
        //                wCreditAmt = 0,
        //                wRefRID = 0,
        //                wOperateTopAmt = 0,
        //                wOperateAvgAmt = 0,
        //                wDetailValue = "",
        //                wCreditDay = 0,
        //                wAgentCode = "",
        //                wFollowBy = 0,
        //                wOutstandingAmt = 0,
        //                wRollingYearAmt = 0,
        //                wOtherComp = ""

        //            };

        //        }
        //        return _Apply2Rst;
        //    }
        //    set {

        //        Set(() => Apply2Rst, ref _Apply2Rst, value);


        //    }
        //}

        //private GetEAgentMDOtherInfoResult _Apply3Rst;

        //public GetEAgentMDOtherInfoResult Apply3Rst {
        //    get {
        //        if (_Apply3Rst == null) {
        //            _Apply3Rst = new GetEAgentMDOtherInfoResult() {

        //                RecordState = "I",
        //                wSeq = 3,
        //                RowID = 0,
        //                wCategory = "APPLY",
        //                wStartDateTime = DateTime.Now,
        //                wEndDateTime = DateTime.Now,
        //                wFromYear = DateTime.Now.Year.ToString(),
        //                wFromMonth = DateTime.Now.Month.ToString().Length == 1 ? "0" + DateTime.Now.Month.ToString() : DateTime.Now.Month.ToString(),
        //                wToYear = DateTime.Now.Year.ToString(),
        //                wToMonth = DateTime.Now.Month.ToString().Length == 1 ? "0" + DateTime.Now.Month.ToString() : DateTime.Now.Month.ToString(),
        //                wCreditDate = DateTime.Now,
        //                wCreditItem = "",
        //                wDetailRemark = "",
        //                wCurrCode = "",
        //                wCreditAmt = 0,
        //                wRefRID = 0,
        //                wOperateTopAmt = 0,
        //                wOperateAvgAmt = 0,
        //                wDetailValue = "",
        //                wCreditDay = 0,
        //                wAgentCode = "",
        //                wFollowBy = 0,
        //                wOutstandingAmt = 0,
        //                wRollingYearAmt = 0,
        //                wOtherComp = ""

        //            };

        //        }
        //        return _Apply3Rst;
        //    }
        //    set {

        //        Set(() => Apply3Rst, ref _Apply3Rst, value);


        //    }
        //}

        //private GetEAgentMDOtherInfoResult _Apply4Rst;

        //public GetEAgentMDOtherInfoResult Apply4Rst {
        //    get {
        //        if (_Apply4Rst == null) {
        //            _Apply4Rst = new GetEAgentMDOtherInfoResult() {

        //                RecordState = "I",
        //                wSeq = 4,
        //                RowID = 0,
        //                wCategory = "APPLY",
        //                wStartDateTime = DateTime.Now,
        //                wEndDateTime = DateTime.Now,
        //                wFromYear = DateTime.Now.Year.ToString(),
        //                wFromMonth = DateTime.Now.Month.ToString().Length == 1 ? "0" + DateTime.Now.Month.ToString() : DateTime.Now.Month.ToString(),
        //                wToYear = DateTime.Now.Year.ToString(),
        //                wToMonth = DateTime.Now.Month.ToString().Length == 1 ? "0" + DateTime.Now.Month.ToString() : DateTime.Now.Month.ToString(),
        //                wCreditDate = DateTime.Now,
        //                wCreditItem = "",
        //                wDetailRemark = "",
        //                wCurrCode = "",
        //                wCreditAmt = 0,
        //                wRefRID = 0,
        //                wOperateTopAmt = 0,
        //                wOperateAvgAmt = 0,
        //                wDetailValue = "",
        //                wCreditDay = 0,
        //                wAgentCode = "",
        //                wFollowBy = 0,
        //                wOutstandingAmt = 0,
        //                wRollingYearAmt = 0,
        //                wOtherComp = ""

        //            };

        //        }
        //        return _Apply4Rst;
        //    }
        //    set {

        //        Set(() => Apply4Rst, ref _Apply4Rst, value);


        //    }
        //}

        //private GetEAgentMDOtherInfoResult _Apply5Rst;

        //public GetEAgentMDOtherInfoResult Apply5Rst {
        //    get {
        //        if (_Apply5Rst == null) {
        //            _Apply5Rst = new GetEAgentMDOtherInfoResult() {

        //                RecordState = "I",
        //                wSeq = 5,
        //                RowID = 0,
        //                wCategory = "APPLY",
        //                wStartDateTime = DateTime.Now,
        //                wEndDateTime = DateTime.Now,
        //                wFromYear = DateTime.Now.Year.ToString(),
        //                wFromMonth = DateTime.Now.Month.ToString().Length == 1 ? "0" + DateTime.Now.Month.ToString() : DateTime.Now.Month.ToString(),
        //                wToYear = DateTime.Now.Year.ToString(),
        //                wToMonth = DateTime.Now.Month.ToString().Length == 1 ? "0" + DateTime.Now.Month.ToString() : DateTime.Now.Month.ToString(),
        //                wCreditDate = DateTime.Now,
        //                wCreditItem = "",
        //                wDetailRemark = "",
        //                wCurrCode = "",
        //                wCreditAmt = 0,
        //                wRefRID = 0,
        //                wOperateTopAmt = 0,
        //                wOperateAvgAmt = 0,
        //                wDetailValue = "",
        //                wCreditDay = 0,
        //                wAgentCode = "",
        //                wFollowBy = 0,
        //                wOutstandingAmt = 0,
        //                wRollingYearAmt = 0,
        //                wOtherComp = ""

        //            };

        //        }
        //        return _Apply5Rst;
        //    }
        //    set {

        //        Set(() => Apply5Rst, ref _Apply5Rst, value);


        //    }
        //}

        //private GetEAgentMDOtherInfoResult _Apply6Rst;

        //public GetEAgentMDOtherInfoResult Apply6Rst {
        //    get {
        //        if (_Apply6Rst == null) {
        //            _Apply6Rst = new GetEAgentMDOtherInfoResult() {

        //                RecordState = "I",
        //                wSeq = 6,
        //                RowID = 0,
        //                wCategory = "APPLY",
        //                wStartDateTime = DateTime.Now,
        //                wEndDateTime = DateTime.Now,
        //                wFromYear = DateTime.Now.Year.ToString(),
        //                wFromMonth = DateTime.Now.Month.ToString().Length == 1 ? "0" + DateTime.Now.Month.ToString() : DateTime.Now.Month.ToString(),
        //                wToYear = DateTime.Now.Year.ToString(),
        //                wToMonth = DateTime.Now.Month.ToString().Length == 1 ? "0" + DateTime.Now.Month.ToString() : DateTime.Now.Month.ToString(),
        //                wCreditDate = DateTime.Now,
        //                wCreditItem = "",
        //                wDetailRemark = "",
        //                wCurrCode = "",
        //                wCreditAmt = 0,
        //                wRefRID = 0,
        //                wOperateTopAmt = 0,
        //                wOperateAvgAmt = 0,
        //                wDetailValue = "",
        //                wCreditDay = 0,
        //                wAgentCode = "",
        //                wFollowBy = 0,
        //                wOutstandingAmt = 0,
        //                wRollingYearAmt = 0,
        //                wOtherComp = ""

        //            };

        //        }
        //        return _Apply6Rst;
        //    }
        //    set {

        //        Set(() => Apply6Rst, ref _Apply6Rst, value);


        //    }
        //}

        #endregion

        #region 第二部分: 申請人資料
        private UcAgentViewModel __ucAgentVM = null;
        public UcAgentViewModel UcAgentVM {
            get {
                if (__ucAgentVM == null) {
                    __ucAgentVM = new UcAgentViewModel(this.FunctionCd);
                    __ucAgentVM.isVisNickName = System.Windows.Visibility.Visible;
                    __ucAgentVM.isNickNameEnabled = true;
                    //__ucAgentVM.isVisbrdAccountType = System.Windows.Visibility.Collapsed;
                    //__ucAgentVM.isVisbrdShareInt = System.Windows.Visibility.Collapsed;
                    //__ucAgentVM.isVisbrdShare = System.Windows.Visibility.Collapsed;
                    //__ucAgentVM.isVisbrdNew = System.Windows.Visibility.Collapsed;
                    //__ucAgentVM.isVisbrdHighDeposit = System.Windows.Visibility.Collapsed;

                    __ucAgentVM.PropertyChanged += __ucAgentVM_PropertyChanged;
                }

                return __ucAgentVM;
            }

            private set {
                Set(() => UcAgentVM, ref __ucAgentVM, value);
            }
        }


        private UcPhotoViewModel _ucPhotoVM;

        public UcPhotoViewModel UcPhotoVM {
            get {
                if (_ucPhotoVM == null) {
                    _ucPhotoVM = new UcPhotoViewModel(Lang.txtAgentPhoto, FileCategory.AGENT.ToString(), "mAgent", null, FileType.PHOTO.ToString(), true);
                    _ucPhotoVM.borderThickness = 0;
                    _ucPhotoVM.isVisReadOnly = Visibility.Collapsed;

                }
                return _ucPhotoVM;
            }
        }

        private UcPhotoViewModel _ucMDPhotoVM;

        public UcPhotoViewModel UcMDPhotoVM {
            get {
                if (_ucMDPhotoVM == null) {
                    _ucMDPhotoVM = new UcPhotoViewModel(Lang.txtAgentPhoto, FileCategory.AgentMD.ToString(), "eAgentMD", null, FileType.PHOTO.ToString(), true);
                    _ucMDPhotoVM.borderThickness = 0;
                    _ucMDPhotoVM.isVisReadOnly = Visibility.Visible;

                }
                return _ucMDPhotoVM;
            }
        }

        private GetAgent_ByKeyResult _agentDtlResult;

        public GetAgent_ByKeyResult AgentDtlResult {
            get {

                return _agentDtlResult;
            }
            set {
                //  if (_agentDtlResult != null)
                //    _agentDtlResult.PropertyChanged -= AgentDtlResult_PropertyChanged;

                Set(() => AgentDtlResult, ref _agentDtlResult, value);

                //if (_agentDtlResult != null)
                //  _agentDtlResult.PropertyChanged += AgentDtlResult_PropertyChanged;

            }
        }

        private string _AgentType;
        public string AgentType {
            get { return _AgentType; }
            set { Set(() => AgentType, ref _AgentType, value); }
        }

        private string _AgentLevel;
        public string AgentLevel {
            get { return _AgentLevel; }
            set { Set(() => AgentLevel, ref _AgentLevel, value); }
        }

        private UcNationViewModel __UcNationVM;

        public UcNationViewModel UcNationVM {
            get {
                if (__UcNationVM == null) {
                    __UcNationVM = new UcNationViewModel();
                    // __UcNationVM.PropertyChanged += UcNationVMCountry_PropertyChanged;
                }
                return __UcNationVM;
            }
        }

        private UcNationViewModel __UcNationFixedAddressVM;

        public UcNationViewModel UcNationFixedAddressVM {
            get {
                if (__UcNationFixedAddressVM == null) {
                    __UcNationFixedAddressVM = new UcNationViewModel();
                    // __UcNationVM.PropertyChanged += UcNationVMCountry_PropertyChanged;
                }
                return __UcNationFixedAddressVM;
            }
        }

        private ObservableCollection<GetAgentLangResult> _agentLangList;

        public ObservableCollection<GetAgentLangResult> AgentLangList {
            get { return _agentLangList; }
            set {
                Set(() => AgentLangList, ref _agentLangList, value);
            }
        }



        private List<Share.Models.Option> _contactMethodList = new List<Share.Models.Option>();
        public List<Share.Models.Option> ContactMethodList {
            get {
                if (_contactMethodList.Count == 0)
                    _contactMethodList = Share.Global.OptionLst.eCommOptLst.Options;
                return _contactMethodList;
            }
            set { Set(() => ContactMethodList, ref _contactMethodList, value); }
        }

        private List<Share.Models.Option> _HasAccountNoteLst = new List<Share.Models.Option>();
        public List<Share.Models.Option> HasAccountNoteLst {
            get {
                if (_HasAccountNoteLst.Count == 0)
                    _HasAccountNoteLst = Share.Global.OptionLst.HasNotOptLst.Options;
                return _HasAccountNoteLst;
            }
            set { Set(() => HasAccountNoteLst, ref _HasAccountNoteLst, value); }
        }

        private UcListV2ViewModel _CustCharaLst;
        public UcListV2ViewModel CustCharaLst {
            get {
                if (_CustCharaLst == null) {

                    foreach (Option op in Share.Global.OptionLst.CustCharOptLst.Options) {
                        op.IsSelected = false;
                    }

                    _CustCharaLst = new UcListV2ViewModel() {
                        ItemList = Share.Global.OptionLst.CustCharOptLst.Options,
                        ShowType = UcListShowType.ComboCheckBox,
                        ItemListName = Lang.txtCharacter,

                        SelectionMode = System.Windows.Controls.SelectionMode.Multiple
                    };

                    // __ServiceChoiceCB.SelectedItem = __ServiceChoiceCB.ItemList[0];
                }

                if (_CustCharaLst != null) {

                }

                return _CustCharaLst;

            }
            //set { Set(() => ServiceChoiceCB, ref __ServiceChoiceCB, value); }
        }

        private UcTelInputListViewModel __UcTelInputVM;

        public UcTelInputListViewModel UcTelInputVM {
            get {
                if (__UcTelInputVM == null) {
                    __UcTelInputVM = new UcTelInputListViewModel();
                }
                return __UcTelInputVM;
            }
        }

        private UcTelInputListViewModel __UcUrgentTelInputVM;

        public UcTelInputListViewModel UcUrgentTelInputVM {
            get {
                if (__UcUrgentTelInputVM == null) {
                    __UcUrgentTelInputVM = new UcTelInputListViewModel();
                }
                return __UcUrgentTelInputVM;
            }
        }


        #endregion

        #region 第三部分: 公司資訊
        private UcNationViewModel __UcNationCompVM;

        public UcNationViewModel UcNationCompVM {
            get {
                if (__UcNationCompVM == null) {
                    __UcNationCompVM = new UcNationViewModel();
                    // __UcNationVM.PropertyChanged += UcNationVMCountry_PropertyChanged;
                }
                return __UcNationCompVM;
            }
        }

        private List<Share.Models.Option> _EmployStatusLst = new List<Share.Models.Option>();
        public List<Share.Models.Option> EmployStatusLst {
            get {
                if (_EmployStatusLst.Count == 0)
                    _EmployStatusLst = Share.Global.OptionLst.EmployStatusOptLst.Options;
                return _EmployStatusLst;
            }
            set { Set(() => EmployStatusLst, ref _EmployStatusLst, value); }
        }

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

        private List<Share.Models.Option> _HasProofAssetsLst = new List<Share.Models.Option>();
        public List<Share.Models.Option> HasProofAssetsLst {
            get {
                if (_HasProofAssetsLst.Count == 0)
                    _HasProofAssetsLst = Share.Global.OptionLst.HasNotOptLst.Options;
                return _HasProofAssetsLst;
            }
            set { Set(() => HasProofAssetsLst, ref _HasProofAssetsLst, value); }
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

        private int _wCompYears = 0;
        public int wCompYears {
            get { return _wCompYears; }
            set {
                Set(() => wCompYears, ref _wCompYears, value);
            }
        }


        #endregion

        #region 第四部分: 過往博彩經驗歷史
        private List<Share.Models.Option> _CompanyYearsOptLst = new List<Share.Models.Option>();
        public List<Share.Models.Option> CompanyYearsOptLst {
            get {
                if (_CompanyYearsOptLst.Count == 0)
                    _CompanyYearsOptLst = Share.Global.OptionLst.CompanyYearsOptLst.Options;
                return _CompanyYearsOptLst;
            }
            set { Set(() => CompanyYearsOptLst, ref _CompanyYearsOptLst, value); }
        }

        private List<Share.Models.Option> _IntermediaryGamingYearsOptLst = new List<Share.Models.Option>();
        public List<Share.Models.Option> IntermediaryGamingYearsOptLst {
            get {
                if (_IntermediaryGamingYearsOptLst.Count == 0)
                    _IntermediaryGamingYearsOptLst = Share.Global.OptionLst.IntermediaryGamingYearsOptLst.Options;
                return _IntermediaryGamingYearsOptLst;
            }
            set { Set(() => IntermediaryGamingYearsOptLst, ref _IntermediaryGamingYearsOptLst, value); }
        }



        private List<Share.Models.Option> _IsOperateExp = new List<Share.Models.Option>();
        public List<Share.Models.Option> IsOperateExp {
            get {
                if (_IsOperateExp.Count == 0)
                    _IsOperateExp = Share.Global.OptionLst.YesNoOptLst.Options;
                return _IsOperateExp;
            }
            set { Set(() => IsOperateExp, ref _IsOperateExp, value); }
        }

        private List<Share.Models.Option> _IsOtherCageRolling = new List<Share.Models.Option>();
        public List<Share.Models.Option> IsOtherCageRolling {
            get {
                if (_IsOtherCageRolling.Count == 0)
                    _IsOtherCageRolling = Share.Global.OptionLst.YesNoOptLst.Options;
                return _IsOtherCageRolling;
            }
            set { Set(() => IsOtherCageRolling, ref _IsOtherCageRolling, value); }
        }

        private List<Share.Models.Option> _IsOtherCageCor = new List<Share.Models.Option>();
        public List<Share.Models.Option> IsOtherCageCor {
            get {
                if (_IsOtherCageCor.Count == 0)
                    _IsOtherCageCor = Share.Global.OptionLst.YesNoOptLst.Options;
                return _IsOtherCageCor;
            }
            set { Set(() => IsOtherCageCor, ref _IsOtherCageCor, value); }
        }

        private List<Share.Models.Option> _IsCageCredit = new List<Share.Models.Option>();
        public List<Share.Models.Option> IsCageCredit {
            get {
                if (_IsCageCredit.Count == 0)
                    _IsCageCredit = Share.Global.OptionLst.YesNoOptLst.Options;
                return _IsCageCredit;
            }
            set { Set(() => IsCageCredit, ref _IsCageCredit, value); }
        }


        #endregion

        #region 忠誠度評級
        private string _SelectedLoyaltyRatingItem = "";
        public string SelectedLoyaltyRatingItem {
            get { return _SelectedLoyaltyRatingItem; }
            set {
                Set(() => SelectedLoyaltyRatingItem, ref _SelectedLoyaltyRatingItem, value);
            }
        }

        private List<Share.Models.Option> _LoyaltyRatingLst = new List<Share.Models.Option>();
        public List<Share.Models.Option> LoyaltyRatingLst {
            get {
                return _LoyaltyRatingLst;
            }
            set { Set(() => LoyaltyRatingLst, ref _LoyaltyRatingLst, value); }
        }

        private GetAgentTypeIdentityLstResult __AgentTypeIdentityLstResult = new GetAgentTypeIdentityLstResult();
        public GetAgentTypeIdentityLstResult AgentTypeIdentityLstResult {
            get {

                return __AgentTypeIdentityLstResult;
            }
            set {
                Set(() => AgentTypeIdentityLstResult, ref __AgentTypeIdentityLstResult, value);
            }
        }


        #endregion

        #region 第五部分: 申請貸款所需文件
        //private string _UploadRule3 = Lang.txtPart6_CreditDoc_Rule3
        //                                                .Replace('x', '&')
        //                                                .Replace('y', '%')
        //                                                .Replace('z', '$');
        //public string UploadRule3 {
        //    get { return _UploadRule3; }
        //    set {
        //        Set(() => UploadRule3, ref _UploadRule3, value);
        //    }
        //}

        //private List<Share.Models.Option> _HasContactHistory = new List<Share.Models.Option>();
        //public List<Share.Models.Option> HasContactHistory {
        //    get {
        //        if (_HasContactHistory.Count == 0)
        //            _HasContactHistory = Share.Global.OptionLst.HasNotOptLst.Options;
        //        return _HasContactHistory;
        //    }
        //    set { Set(() => HasContactHistory, ref _HasContactHistory, value); }
        //}

        #endregion

        private GetEAgentMDInfoResult _GetEAgentMDInfoRst;
        public GetEAgentMDInfoResult GetEAgentMDInfoRst {
            get {
                if (_GetEAgentMDInfoRst == null) {
                    _GetEAgentMDInfoRst = new GetEAgentMDInfoResult();
                    _GetEAgentMDInfoRst.PropertyChanged -= GetEAgentMDInfoRst_PropertyChanged;
                    _GetEAgentMDInfoRst.PropertyChanged += GetEAgentMDInfoRst_PropertyChanged;
                }
                return _GetEAgentMDInfoRst;
            }
            set {
                Set(() => GetEAgentMDInfoRst, ref _GetEAgentMDInfoRst, value);
                if (GetEAgentMDInfoRst != null) {
                    GetEAgentMDInfoRst.PropertyChanged -= GetEAgentMDInfoRst_PropertyChanged;
                    GetEAgentMDInfoRst.PropertyChanged += GetEAgentMDInfoRst_PropertyChanged;
                }
            }
        }

        private DataList<GetEAgentMDCompInfoResult> _GetEAgentMDCompInfoRst;
        public DataList<GetEAgentMDCompInfoResult> GetEAgentMDCompInfoRst {
            get {
                if (_GetEAgentMDCompInfoRst == null)
                    _GetEAgentMDCompInfoRst = new DataList<GetEAgentMDCompInfoResult>();
                return _GetEAgentMDCompInfoRst;
            }
            set {
                Set(() => GetEAgentMDCompInfoRst, ref _GetEAgentMDCompInfoRst, value);

            }
        }

        private List<GetEAgentMDCompInfoResult> _DeleteEAgentMDCompInfoLst;
        public List<GetEAgentMDCompInfoResult> DeleteEAgentMDCompInfoLst {
            get {
                if (_DeleteEAgentMDCompInfoLst == null)
                    _DeleteEAgentMDCompInfoLst = new List<GetEAgentMDCompInfoResult>();
                return _DeleteEAgentMDCompInfoLst;
            }
            set {
                Set(() => DeleteEAgentMDCompInfoLst, ref _DeleteEAgentMDCompInfoLst, value);
            }
        }



        //    get {
        //        //if (_GetEAgentMDCompInfoRst == null)
        //        //    _GetEAgentMDCompInfoRst = new GetEAgentMDCompInfoResult() {
        //        //        wListedNo = "",
        //        //        wIsListed = 'N',
        //        //        RowID = 0,
        //        //        wBlock = "",
        //        //        wBuilding = "",
        //        //        wBusiness = "",
        //        //        wCityCode = "",
        //        //        wCompAsset = "",
        //        //        wCompName = "",
        //        //        wCompNationality = "",
        //        //        wCompScale = "",
        //        //        wCompType = "",
        //        //        wCountyCode = "",
        //        //        wEstablishment = "",
        //        //        wFloor = "",
        //        //        wHasAssetCert = 'N',
        //        //        wHouse = "",
        //        //        wNationality = "",
        //        //        wPosition = "",
        //        //        wPostCode = "",
        //        //        wProvinceCode = "",
        //        //        wRefRID = 0,
        //        //        wStreetCode = "",
        //        //        wWorkInfo = "",
        //        //        RecordState = "N",


        //        //    };
        //        return _GetEAgentMDCompInfoRst;
        //    }
        //    set {
        //        Set(() => GetEAgentMDCompInfoRst, ref _GetEAgentMDCompInfoRst, value);
        //        //if (GetEAgentMDCompInfoRst != null) {
        //        //    GetEAgentMDCompInfoRst.PropertyChanged -= GetEAgentMDCompInfoRst_PropertyChanged;
        //        //    GetEAgentMDCompInfoRst.PropertyChanged += GetEAgentMDCompInfoRst_PropertyChanged;
        //        //}
        //    }
        //}

        private List<GetEAgentMDOtherInfoResult> _GetEAgentMDOtherInfoLst_ToDel;
        public List<GetEAgentMDOtherInfoResult> GetEAgentMDOtherInfoLst_ToDel {
            get {
                if (_GetEAgentMDOtherInfoLst_ToDel == null)
                    _GetEAgentMDOtherInfoLst_ToDel = new List<GetEAgentMDOtherInfoResult>();
                return _GetEAgentMDOtherInfoLst_ToDel;
            }
            set {
                Set(() => GetEAgentMDOtherInfoLst_ToDel, ref _GetEAgentMDOtherInfoLst_ToDel, value);
            }
        }

        private List<GetEAgentMDOtherInfoResult> _GetEAgentMDOtherInfoLst;
        public List<GetEAgentMDOtherInfoResult> GetEAgentMDOtherInfoLst {
            get {
                if (_GetEAgentMDOtherInfoLst == null)
                    _GetEAgentMDOtherInfoLst = new List<GetEAgentMDOtherInfoResult>();
                return _GetEAgentMDOtherInfoLst;
            }
            set {
                Set(() => GetEAgentMDOtherInfoLst, ref _GetEAgentMDOtherInfoLst, value);
            }
        }
        private List<GetEAgentMDOtherInfoResult> _DeleteEAgentMDOtherInfoLst;
        public List<GetEAgentMDOtherInfoResult> DeleteAgentMDOtherInfoLst {
            get {
                if (_DeleteEAgentMDOtherInfoLst == null)
                    _DeleteEAgentMDOtherInfoLst = new List<GetEAgentMDOtherInfoResult>();
                return _DeleteEAgentMDOtherInfoLst;
            }
            set {
                Set(() => GetEAgentMDOtherInfoLst, ref _GetEAgentMDOtherInfoLst, value);
            }
        }

        private DataList<GetEAgentMDOtherInfoResult> _GetEAgentMDOtherInfoLst_Operate;
        public DataList<GetEAgentMDOtherInfoResult> GetEAgentMDOtherInfoLst_Operate {
            get {
                if (_GetEAgentMDOtherInfoLst_Operate == null)
                    _GetEAgentMDOtherInfoLst_Operate = new DataList<GetEAgentMDOtherInfoResult>();
                return _GetEAgentMDOtherInfoLst_Operate;
            }
            set {
                Set(() => GetEAgentMDOtherInfoLst_Operate, ref _GetEAgentMDOtherInfoLst_Operate, value);

            }
        }

        private GetEAgentMDOtherInfoResult _SelectedOperateRst;
        public GetEAgentMDOtherInfoResult SelectedOperateRst {
            get {
                if (_SelectedOperateRst == null)
                    _SelectedOperateRst = new GetEAgentMDOtherInfoResult();

                return _SelectedOperateRst;
            }
            set {

                Set(() => SelectedOperateRst, ref _SelectedOperateRst, value);
                if (SelectedOperateRst != null) {
                    SelectedOperateRst.PropertyChanged -= SelectedOperateRst_PropertyChanged;
                    SelectedOperateRst.PropertyChanged += SelectedOperateRst_PropertyChanged;
                }

            }
        }


        private DataList<GetEAgentMDOtherInfoResult> _GetEAgentMDOtherInfoLst_OtherRolling;
        public DataList<GetEAgentMDOtherInfoResult> GetEAgentMDOtherInfoLst_OtherRolling {
            get {
                if (_GetEAgentMDOtherInfoLst_OtherRolling == null)
                    _GetEAgentMDOtherInfoLst_OtherRolling = new DataList<GetEAgentMDOtherInfoResult>();
                return _GetEAgentMDOtherInfoLst_OtherRolling;
            }
            set {
                Set(() => GetEAgentMDOtherInfoLst_OtherRolling, ref _GetEAgentMDOtherInfoLst_OtherRolling, value);
            }
        }

        private GetEAgentMDOtherInfoResult _SelectedOtherRolling;
        public GetEAgentMDOtherInfoResult SelectedOtherRolling {
            get {
                if (_SelectedOtherRolling == null)
                    _SelectedOtherRolling = new GetEAgentMDOtherInfoResult();

                return _SelectedOtherRolling;
            }
            set {
                Set(() => SelectedOtherRolling, ref _SelectedOtherRolling, value);
                if (SelectedOtherRolling != null) {
                    SelectedOtherRolling.PropertyChanged -= SelectedOtherRolling_PropertyChanged;
                    SelectedOtherRolling.PropertyChanged += SelectedOtherRolling_PropertyChanged;
                }
            }
        }

        private DataList<GetEAgentMDOtherInfoResult> _GetEAgentMDOtherInfoLst_OtherCasino;
        public DataList<GetEAgentMDOtherInfoResult> GetEAgentMDOtherInfoLst_OtherCasino {
            get {
                if (_GetEAgentMDOtherInfoLst_OtherCasino == null)
                    _GetEAgentMDOtherInfoLst_OtherCasino = new DataList<GetEAgentMDOtherInfoResult>();
                return _GetEAgentMDOtherInfoLst_OtherCasino;
            }
            set {
                Set(() => GetEAgentMDOtherInfoLst_OtherCasino, ref _GetEAgentMDOtherInfoLst_OtherCasino, value);
            }
        }

        private GetEAgentMDOtherInfoResult _SelectedOtherCasino;
        public GetEAgentMDOtherInfoResult SelectedOtherCasino {
            get {
                if (_SelectedOtherCasino == null)
                    _SelectedOtherCasino = new GetEAgentMDOtherInfoResult();

                return _SelectedOtherCasino;
            }
            set {
                Set(() => SelectedOtherCasino, ref _SelectedOtherCasino, value);
                if (SelectedOtherCasino != null) {
                    SelectedOtherCasino.PropertyChanged -= SelectedOtherCasino_PropertyChanged;
                    SelectedOtherCasino.PropertyChanged += SelectedOtherCasino_PropertyChanged;
                }

            }
        }

        private DataList<GetEAgentMDOtherInfoResult> _GetEAgentMDOtherInfoLst_CasinoCredit;
        public DataList<GetEAgentMDOtherInfoResult> GetEAgentMDOtherInfoLst_CasinoCredit {
            get {
                if (_GetEAgentMDOtherInfoLst_CasinoCredit == null)
                    _GetEAgentMDOtherInfoLst_CasinoCredit = new DataList<GetEAgentMDOtherInfoResult>();
                return _GetEAgentMDOtherInfoLst_CasinoCredit;
            }
            set {
                Set(() => GetEAgentMDOtherInfoLst_CasinoCredit, ref _GetEAgentMDOtherInfoLst_CasinoCredit, value);
            }
        }

        private GetEAgentMDOtherInfoResult _SelectedCasinoCredit;
        public GetEAgentMDOtherInfoResult SelectedCasinoCredit {
            get {
                if (_SelectedCasinoCredit == null)
                    _SelectedCasinoCredit = new GetEAgentMDOtherInfoResult();

                return _SelectedCasinoCredit;
            }
            set {
                Set(() => SelectedCasinoCredit, ref _SelectedCasinoCredit, value);
                if (SelectedCasinoCredit != null) {
                    SelectedCasinoCredit.PropertyChanged -= SelectedCasinoCredit_PropertyChanged;
                    SelectedCasinoCredit.PropertyChanged += SelectedCasinoCredit_PropertyChanged;
                }

            }
        }

        //private DataList<GetEAgentMDOtherInfoResult> _GetEAgentMDOtherInfoLst_MeetHistory;
        //public DataList<GetEAgentMDOtherInfoResult> GetEAgentMDOtherInfoLst_MeetHistory {
        //    get {
        //        if (_GetEAgentMDOtherInfoLst_MeetHistory == null)
        //            _GetEAgentMDOtherInfoLst_MeetHistory = new DataList<GetEAgentMDOtherInfoResult>();
        //        return _GetEAgentMDOtherInfoLst_MeetHistory;
        //    }
        //    set {
        //        Set(() => GetEAgentMDOtherInfoLst_MeetHistory, ref _GetEAgentMDOtherInfoLst_MeetHistory, value);
        //    }
        //}
        //private GetEAgentMDOtherInfoResult _SelectedMeetCustomer;
        //public GetEAgentMDOtherInfoResult SelectedMeetCustomer {
        //    get {
        //        if (_SelectedMeetCustomer == null)
        //            _SelectedMeetCustomer = new GetEAgentMDOtherInfoResult();

        //        return _SelectedMeetCustomer;
        //    }
        //    set {
        //        Set(() => SelectedCasinoCredit, ref _SelectedMeetCustomer, value);
        //        if (SelectedMeetCustomer != null) {
        //            SelectedMeetCustomer.PropertyChanged -= SelectedMeetCustomer_PropertyChanged;
        //            SelectedMeetCustomer.PropertyChanged += SelectedMeetCustomer_PropertyChanged;
        //        }

        //    }
        //}

        //private DataList<GetEAgentMDOtherInfoResult> _GetEAgentMDOtherInfoLst_Desc;
        //public DataList<GetEAgentMDOtherInfoResult> GetEAgentMDOtherInfoLst_Desc {
        //    get {
        //        if (_GetEAgentMDOtherInfoLst_Desc == null)
        //            _GetEAgentMDOtherInfoLst_Desc = new DataList<GetEAgentMDOtherInfoResult>();
        //        return _GetEAgentMDOtherInfoLst_Desc;
        //    }
        //    set {
        //        Set(() => GetEAgentMDOtherInfoLst_Desc, ref _GetEAgentMDOtherInfoLst_Desc, value);
        //    }
        //}
        //private GetEAgentMDOtherInfoResult _SelectedDesc;
        //public GetEAgentMDOtherInfoResult SelectedDesc {
        //    get {
        //        if (_SelectedDesc == null)
        //            _SelectedDesc = new GetEAgentMDOtherInfoResult();

        //        return _SelectedDesc;
        //    }
        //    set {
        //        Set(() => SelectedDesc, ref _SelectedDesc, value);
        //        if (SelectedDesc != null) {
        //            SelectedDesc.PropertyChanged -= SelectedDesc_PropertyChanged;
        //            SelectedDesc.PropertyChanged += SelectedDesc_PropertyChanged;
        //        }

        //    }
        //}

        private GetAgentMDTelResult _GetAgentMDTel_Agent;

        public GetAgentMDTelResult GetAgentMDTel_Agent {
            get {
                if (_GetAgentMDTel_Agent == null)
                    _GetAgentMDTel_Agent = new GetAgentMDTelResult() {

                        wSeq = 1,
                        wType = "AGENT",
                        wCountryCode = "",
                        wDialCode = "",
                        wRefRID = 0,
                        wTel = "",
                        RowID = 0,
                        wRelation = "",
                        RecordState = "I",


                    };

                return _GetAgentMDTel_Agent;
            }
            set {
                Set(() => GetAgentMDTel_Agent, ref _GetAgentMDTel_Agent, value);


            }
        }


        private GetAgentMDTelResult _GetAgentMDTel_Urgent;

        public GetAgentMDTelResult GetAgentMDTel_Urgent {
            get {
                if (_GetAgentMDTel_Urgent == null)
                    _GetAgentMDTel_Urgent = new GetAgentMDTelResult() {

                        wSeq = 1,
                        wType = "URGENT",
                        wCountryCode = "",
                        wDialCode = "",
                        wRefRID = 0,
                        wTel = "",
                        RowID = 0,
                        wRelation = "",
                        RecordState = "I",


                    };

                return _GetAgentMDTel_Urgent;
            }
            set {
                Set(() => GetAgentMDTel_Urgent, ref _GetAgentMDTel_Urgent, value);


            }
        }

        private GetAgentMDTelResult _GetAgentMDTel_Comp;

        public GetAgentMDTelResult GetAgentMDTel_Comp {
            get {
                if (_GetAgentMDTel_Comp == null)
                    _GetAgentMDTel_Comp = new GetAgentMDTelResult() {
                        wSeq = 1,
                        wType = "COMP",
                        wCountryCode = "",
                        wDialCode = "",
                        wRefRID = 0,
                        wTel = "",
                        RowID = 0,
                        wRelation = "",
                        RecordState = "I"


                    };

                return _GetAgentMDTel_Comp;
            }
            set {
                Set(() => GetAgentMDTel_Comp, ref _GetAgentMDTel_Comp, value);


            }
        }

        private List<GetAgentMDTelResult> _GetAgentMDTelLst;
        public List<GetAgentMDTelResult> GetAgentMDTelLst {
            get {
                if (_GetAgentMDTelLst == null)
                    _GetAgentMDTelLst = new List<GetAgentMDTelResult>();
                return _GetAgentMDTelLst;
            }
            set {
                Set(() => GetAgentMDTelLst, ref _GetAgentMDTelLst, value);
            }
        }


        private long _curRefID = 0;
        public long curRefID {
            get { return _curRefID; }
            set {
                Set(() => curRefID, ref _curRefID, value);
            }
        }

        //private string _curRefNo = "";
        //public string curRefNo {
        //    get { return _curRefNo; }
        //    set {
        //        Set(() => curRefNo, ref _curRefNo, value);
        //    }
        //}

        //private string _curApproveStatus = Lang.txtNotApprove;
        //public string curApproveStatus {
        //    get { return _curApproveStatus; }
        //    set {
        //        Set(() => curApproveStatus, ref _curApproveStatus, value);
        //    }
        //}

        private int _wEditCount = 0;
        public int wEditCount {
            get { return _wEditCount; }
            set {
                Set(() => wEditCount, ref _wEditCount, value);
            }
        }
        private bool _IsApprove = false;
        public bool IsApprove {
            get { return _IsApprove; }
            set {
                Set(() => IsApprove, ref _IsApprove, value);
            }
        }

        private bool _AllowEditAgent = true;
        public bool AllowEditAgent {
            get { return _AllowEditAgent; }
            set {
                Set(() => AllowEditAgent, ref _AllowEditAgent, value);
            }
        }

        private bool _AllowEditAgentInfo = true;
        public bool AllowEditAgentInfo {
            get { return _AllowEditAgentInfo; }
            set {
                Set(() => AllowEditAgentInfo, ref _AllowEditAgentInfo, value);
            }
        }

        private bool _AllowEditIDNo = true;
        public bool AllowEditIDNo {
            get { return _AllowEditIDNo; }
            set {
                Set(() => AllowEditIDNo, ref _AllowEditIDNo, value);
            }
        }




        private Visibility _ShowDoc = Visibility.Collapsed;
        public Visibility ShowDoc {
            get { return _ShowDoc; }
            set {
                Set(() => ShowDoc, ref _ShowDoc, value);
            }
        }


        private long _curAuth = 0;
        public long curAuth {
            get { return _curAuth; }
            set {
                Set(() => curAuth, ref _curAuth, value);
            }
        }

        private int _curEditCount = 0;
        public int curEditCount {
            get { return _curEditCount; }
            set {
                Set(() => curEditCount, ref _curEditCount, value);
            }
        }

        #endregion "getters and setters"

        #region "Command"

        //public ICommand __addTelCommand;

        //public ICommand AddTelCommand {
        //    get {
        //        if (__addTelCommand == null) {
        //            __addTelCommand = new RelayCommand(() => this.OnAddTelCommand(), () => true);
        //        }

        //        return __addTelCommand;
        //    }
        //}


        public ICommand __addUrgentTelCommand;

        public ICommand AddUrgentTelCommand {
            get {
                if (__addUrgentTelCommand == null) {
                    __addUrgentTelCommand = new RelayCommand(() => this.OnAddUrgentTelCommand(), () => true);
                }

                return __addUrgentTelCommand;
            }
        }

        //public ICommand _ChangeEstablishmentCommand;

        //public ICommand ChangeEstablishmentCommand {
        //    get {
        //        if (_ChangeEstablishmentCommand == null) {
        //            _ChangeEstablishmentCommand = new RelayCommand(() => this.OnChangeEstablishmentCommand(), () => true);
        //        }

        //        return _ChangeEstablishmentCommand;
        //    }
        //}

        private ICommand _AddOtherLstCommand;

        public ICommand AddOtherLstCommand {
            get {
                if (_AddOtherLstCommand == null) {
                    _AddOtherLstCommand = new RelayCommand<string>((param) => OnAddOtherLstCommand(param));
                }
                return _AddOtherLstCommand;
            }
        }

        private ICommand _DelOperateCommand;

        public ICommand DelOperateCommand {
            get {
                if (_DelOperateCommand == null) {
                    _DelOperateCommand = new RelayCommand<object>((param) => OnDelOperateCommand(param));

                }
                return _DelOperateCommand;
            }
        }

        private ICommand _DelOtherRollingCommand;

        public ICommand DelOtherRollingCommand {
            get {
                if (_DelOtherRollingCommand == null) {
                    _DelOtherRollingCommand = new RelayCommand<object>((param) => OnDelOtherRollingCommand(param));

                }
                return _DelOtherRollingCommand;
            }
        }

        private ICommand _DelOtherCasinoCommand;

        public ICommand DelOtherCasinoCommand {
            get {
                if (_DelOtherCasinoCommand == null) {
                    _DelOtherCasinoCommand = new RelayCommand<object>((param) => OnDelOtherCasinoCommand(param));

                }
                return _DelOtherCasinoCommand;
            }
        }

        private ICommand _DelCasinoCreditCommand;

        public ICommand DelCasinoCreditCommand {
            get {
                if (_DelCasinoCreditCommand == null) {
                    _DelCasinoCreditCommand = new RelayCommand<object>((param) => OnDelCasinoCreditCommand(param));

                }
                return _DelCasinoCreditCommand;
            }
        }

        //private ICommand _DelMeetHistoryCommand;

        //public ICommand DelMeetHistoryCommand {
        //    get {
        //        if (_DelMeetHistoryCommand == null) {
        //            _DelMeetHistoryCommand = new RelayCommand<object>((param) => OnDelMeetHistoryCommand(param));

        //        }
        //        return _DelMeetHistoryCommand;
        //    }
        //}

        //private ICommand _DelDescCommand;

        //public ICommand DelDescCommand {
        //    get {
        //        if (_DelDescCommand == null) {
        //            _DelDescCommand = new RelayCommand<object>((param) => OnDelDescCommand(param));

        //        }
        //        return _DelDescCommand;
        //    }
        //}

        private ICommand _ApproveCommand;

        public ICommand ApproveCommand {
            get {
                if (_ApproveCommand == null) {
                    _ApproveCommand = new RelayCommand(() => this.OnApproveCommand(), () => true);

                }
                return _ApproveCommand;
            }
        }

        private ICommand _GetAgentMDInfoCommand;

        public ICommand GetAgentMDInfoCommand {
            get {
                if (_GetAgentMDInfoCommand == null) {
                    _GetAgentMDInfoCommand = new RelayCommand(() => OnGetAgentMDInfoCommand(), () => true);

                }
                return _GetAgentMDInfoCommand;
            }
        }



        //public ICommand __AddOperateExp;

        //public ICommand AddOperateExp {
        //    get {
        //        if (__AddOperateExp == null) {
        //            __AddOperateExp = new RelayCommand(() => this.OnAddUrgentTelCommand(), () => true);
        //        }

        //        return __addUrgentTelCommand;
        //    }
        //}

        private ICommand __AddNewCompInfoCommand;
        public ICommand AddNewCompInfoCommand {
            get {
                if (__AddNewCompInfoCommand == null) {
                    __AddNewCompInfoCommand = new RelayCommand<object>((param) => AddNewCompInfo());
                }
                return __AddNewCompInfoCommand;
            }
        }

        private ICommand _DelCompInfoCommand;

        public ICommand DelCompInfoCommand {
            get {
                if (_DelCompInfoCommand == null) {
                    _DelCompInfoCommand = new RelayCommand<object>((param) => OnDelCompInfoCommand((GetEAgentMDCompInfoResult)param));

                }
                return _DelCompInfoCommand;
            }
        }


        #endregion "Command"

        #region "public function"
        public override void Set_ViewModel() {
            //Set ViewModel Setting
            FunctionCd = ViewModelCode.MDAGENTINFODTL;
            TitleName = Lang.typeMDAGENTINFODTL_Core;

            base.Set_ViewModel();
        }

        public override void Preload() {

            if (MDCompLst.Count == 0) {
                foreach (var item in SysInfo.mLookup.Where(x => x.wType == "MDCOMP").OrderBy(x => x.wSeqNo)) {
                    MDCompLst.Add(new Option() {
                        Key = item.wCode,
                        Title = item.wTitle
                    });
                }

                RaisePropertyChanged("MDCompLst");

            }

            InitControl();

            if (ParamIn != null) {
                GetEAgentMDLstRp _rp = new GetEAgentMDLstRp();
                if (ParamIn.bAgentCodeIn != null) {
                    _rp = _repository.GetEAgentMDLst(new GetEAgentMDLstRt {
                        pRefNo = "",
                        pAgentCodeIn = ParamIn.bAgentCodeIn,
                        pAgentCName = "",
                        pTeamRid = 0,
                        pUsrRid = 0,
                        pIDNo = "",
                        pIsAgent = ""
                    });
                    if (_rp.wLst.Count() > 0) {
                        ParamIn.bActionType = ActionType.UPDATE;
                    } else {
                        ParamIn.bActionType = ActionType.INSERT;
                    }
                }

                if (ParamIn.bActionType == ActionType.UPDATE) {
                    AllowEditAgent = false;
                    AllowEditIDNo = false;
                    ShowDoc = Visibility.Visible;
                    GetEAgentMDLstResult _Lst = new GetEAgentMDLstResult();
                    if (ParamIn.bData != null) {
                        _Lst = (GetEAgentMDLstResult)ParamIn.bData;
                    } else if (_rp.wLst.Count() > 0) {
                        _Lst = _rp.wLst.FirstOrDefault();
                    }
                    ViewModelTitle = Lang.typeMDAGENTINFODTL_Core;
                    this.curRefID = _Lst.RowID;
                    //this.curRefNo = _Lst.wRefNo;
                    //this.curApproveStatus = _Lst.wStatus == 'C' ? Lang.txtIsApprove : Lang.txtNotApprove;
                    this.curAuth = _Lst.wAuthBy;
                    //this.wEditCount = _Lst.wEditCount;
                    // GetEAgentMDLstResult _model = (GetEAgentMDLstResult)ParamIn.bData;
                    this.wEditCount = _Lst.wEditCount;
                    this.UcAgentVM.wAgentCodeIn = _Lst.wAgentCodeIn;
                    //UcDepartmentVM.SelectedTeam = UcDepartmentVM.TeamResult.Where(x => x.RowID == _Lst.wTeamRid).FirstOrDefault();
                    //UcDepartmentVM.wTeamRid = _Lst.wTeamRid;
                    //UcTeamMemberVM.SelectedTeam = UcDepartmentVM.TeamResult.Where(x => x.RowID == _Lst.wTeamRid).FirstOrDefault();
                    //UcTeamMemberVM.SelectedTeamMember = UcTeamMemberVM.TeamMemberResult.Where(x => x.wUsrId == _Lst.wUsrId).FirstOrDefault();
                    //UcTeamMemberVM.wTeamMemberRid = _Lst.wFollowBy;

                    AgentLevel = (string)(new OptionConverter().Convert(_Lst.wAgentLevel, new AgentAccountTypeLst().GetType(), AgentAccountTypeLst.Options_All, null));
                    AgentType = (string)(new OptionConverter().Convert(_Lst.wAgentType, new AgentGamblersOptLst().GetType(), AgentGamblersOptLst.Options, null));
                    UpdateLoyaltyRatingLst(_Lst.wAgentCodeIn);
                    //UcFollowDateVM.wDate = _Lst.wFollowDt;
                    //GetUsrByRowId(_Lst.wFollowBy);
                    //FollowUsrId = _Lst.wUsrId;
                    LoadEAgentMDInfo(_Lst.RowID, _Lst.wAgentCodeIn, _Lst.wIDNo);
                    LoadEAgentMDCompInfo(_Lst.RowID);
                    LoadEAgentMDOtherInfo(_Lst.RowID);
                    LoadGetAgentMDTel(_Lst.RowID, "");
                    //Load_AgentMDDoc();

                    if (!string.IsNullOrEmpty(_Lst.wAgentCodeIn)) {
                        AllowEditAgentInfo = false;
                        ShowAgentPhoto = Visibility.Visible;
                        ShowAgentContact = Visibility.Visible;
                        ShowIDContact = Visibility.Collapsed;
                        ShowIDPhoto = Visibility.Collapsed;
                    }

                    UcMDPhotoVM.wRefRID = _Lst.RowID;
                    UcMDPhotoVM.title = "";
                    IsEnableGetAgentMDInfo = false;



                    //UcMDPhotoVM.isVisReadOnly = Visibility.Collapsed;
                    //this.Set_CommandEnable(CommandLst.ApproveCommand, false);
                    // this.Set_CommandEnable(CommandLst.SaveCommand, false);
                    //this.Set_CommandEnable(CommandLst.DelCommand, false);
                    this.Set_CommandEnable(CommandLst.AddCommand, false);




                    // SearchStr = _Lst.RowID.ToString();
                    //  LogData();

                } else {
                    //this.Set_CommandEnable(CommandLst.ApproveCommand, false);
                    //this.Set_CommandEnable(CommandLst.DelCommand, false);
                    this.Set_CommandEnable(CommandLst.AddCommand, false);
                    ViewModelTitle = Lang.txtAddNewMDAGENTINFODTL;
                    IsEnableGetAgentMDInfo = true;
                    if (ParamIn.bAgentCodeIn != null) {
                        __ucAgentVM.wAgentCodeIn = ParamIn.bAgentCodeIn;

                        this.Set_CommandEnable(CommandLst.AddCommand, false);
                    }
                    ShowLoyaltyRating = Visibility.Collapsed;
                }
            }

            base.Preload();
        }


        #endregion


        #region "private function"

        //private async void LogData() {
        //    await SetUserEnquiryLog(UserEnquiryType.USER, "VIEW");
        //}

        //private void UcDepartmentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "SelectedTeam":

        //            UcTeamMemberVM.SelectedTeam = UcDepartmentVM.SelectedTeam;
        //            UcTeamMemberVM.wTeamRid = UcDepartmentVM.SelectedTeam.RowID;
        //            Recomm = UcDepartmentVM.SelectedTeam.wManagerCName;
        //            RecommID = UcDepartmentVM.SelectedTeam.wManagerUsrRid ?? 0;
        //            break;
        //        case "SelectedTeamMember":
        //            //UcTeamMemberVM.SelectedTeamMember = UcTeamMemberVM.SelectedTeamMember.;

        //            break;
        //    }
        //}


        //private void UcTeamMemberVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
        //    switch (e.PropertyName) {
        //        case "wTeamMemberRid":
        //            GetUsrByRowId(UcTeamMemberVM.wTeamMemberRid);
        //            break;

        //    }
        //}

        private void __ucAgentVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "wAgentCodeIn") {
                if (!string.IsNullOrEmpty(__ucAgentVM.wAgentCodeIn)) {
                    GetEAgentMDLstRp _rp2 = new GetEAgentMDLstRp();
                    _rp2 = _repository.GetEAgentMDLst(new GetEAgentMDLstRt {
                        pRefNo = "",
                        pAgentCodeIn = __ucAgentVM.wAgentCodeIn,
                        pAgentCName = "",
                        pTeamRid = 0,
                        pUsrRid = 0,
                        pIDNo = "",
                        pIsAgent = ""
                    });
                    if (_rp2.msg == "OK" && _rp2.wLst.Count() > 0) {
                        AgentLevel = (string)(new OptionConverter().Convert(_rp2.wLst.FirstOrDefault().wAgentLevel, new AgentAccountTypeLst().GetType(), AgentAccountTypeLst.Options_All, null));
                        AgentType = (string)(new OptionConverter().Convert(_rp2.wLst.FirstOrDefault().wAgentType, new AgentGamblersOptLst().GetType(), AgentGamblersOptLst.Options, null));
                        __ucAgentVM.wIsEnabled = false;
                    }

                    if (!string.IsNullOrEmpty(__ucAgentVM.wAccountType) && _rp2.wLst.Count() == 0)
                        AgentLevel = __ucAgentVM.wAccountType;
                    if (!string.IsNullOrEmpty(__ucAgentVM.wAgentType) && _rp2.wLst.Count() == 0)
                        AgentType = __ucAgentVM.wAgentType;

                    //GetAgentTypeIdentityLst(__ucAgentVM.wAgentCodeIn);
                    //GetAgentDtl(Convert.ToInt64(__ucAgentVM.wAgentCodeIn));
                    UcPhotoVM.ClearPhoto();
                    UcPhotoVM.wRefRID = Convert.ToInt64(__ucAgentVM.wAgentCodeIn);
                    UcPhotoVM.title = "";


                    if (curRefID == 0)
                        LoadGetEAgentLastRecord(__ucAgentVM.wAgentCodeIn, GetEAgentMDInfoRst.wIDNo);

                    UpdateLoyaltyRatingLst(__ucAgentVM.wAgentCodeIn);
                    ShowAgentPhoto = Visibility.Visible;
                    ShowAgentContact = Visibility.Visible;
                    ShowIDContact = Visibility.Collapsed;
                    ShowIDPhoto = Visibility.Collapsed;

                    AllowEditAgentInfo = false;
                    AllowEditIDNo = false;
                    UcTelInputVM.LoadUsrSMSTel_ByAgentCodeIn(__ucAgentVM.wAgentCodeIn);
                }
            }

        }

        private void SelectedOperateRst_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {


            switch (e.PropertyName) {
                case "wOtherComp":
                    if (((GetEAgentMDOtherInfoResult)sender).wOtherComp == "OTHER")
                        ((GetEAgentMDOtherInfoResult)sender).wIsEnableOtherCasino = true;
                    else {
                        ((GetEAgentMDOtherInfoResult)sender).wIsEnableOtherCasino = false;
                        ((GetEAgentMDOtherInfoResult)sender).wOtherCasino = "";
                    }

                     ((GetEAgentMDOtherInfoResult)sender).RecordState = ((GetEAgentMDOtherInfoResult)sender).RecordState == "I" ? "I" : "U";
                    break;
                case "wOtherCasino":
                case "wAgentCode":
                case "wCurrCode":
                case "wOperateTopAmt":
                case "wOperateAvgAmt":
                case "wDetailValue":
                case "wDetailRemark":
                    ((GetEAgentMDOtherInfoResult)sender).RecordState = ((GetEAgentMDOtherInfoResult)sender).RecordState == "I" ? "I" : "U";
                    break;
                case "wFromYear":
                case "wFromMonth":
                    DateTime _startdate;
                    if (((GetEAgentMDOtherInfoResult)sender).wFromYear != null && ((GetEAgentMDOtherInfoResult)sender).wFromMonth != null) {
                        _startdate = new DateTime(Convert.ToInt32(((GetEAgentMDOtherInfoResult)sender).wFromYear),
                            Convert.ToInt32(((GetEAgentMDOtherInfoResult)sender).wFromMonth), 1);

                        ((GetEAgentMDOtherInfoResult)sender).wStartDateTime = _startdate;
                        ((GetEAgentMDOtherInfoResult)sender).RecordState = ((GetEAgentMDOtherInfoResult)sender).RecordState == "I" ? "I" : "U";
                    }
                    break;
                case "wToYear":
                case "wToMonth":
                    DateTime _enddate;
                    if (((GetEAgentMDOtherInfoResult)sender).wToYear != null && ((GetEAgentMDOtherInfoResult)sender).wToMonth != null) {
                        _enddate = new DateTime(Convert.ToInt32(((GetEAgentMDOtherInfoResult)sender).wToYear),
                            Convert.ToInt32(((GetEAgentMDOtherInfoResult)sender).wToMonth), 1);
                        ((GetEAgentMDOtherInfoResult)sender).wStartDateTime = _enddate;
                        ((GetEAgentMDOtherInfoResult)sender).RecordState = ((GetEAgentMDOtherInfoResult)sender).RecordState == "I" ? "I" : "U";
                    }
                    break;

            }

            SelectedOperateRst = (GetEAgentMDOtherInfoResult)sender;
        }


        private void SelectedOtherRolling_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {


            switch (e.PropertyName) {
                case "wOtherComp":
                    if (((GetEAgentMDOtherInfoResult)sender).wOtherComp == "OTHER")
                        ((GetEAgentMDOtherInfoResult)sender).wIsEnableOtherCasino = true;
                    else {
                        ((GetEAgentMDOtherInfoResult)sender).wIsEnableOtherCasino = false;
                        ((GetEAgentMDOtherInfoResult)sender).wOtherCasino = "";
                    }

                     ((GetEAgentMDOtherInfoResult)sender).RecordState = ((GetEAgentMDOtherInfoResult)sender).RecordState == "I" ? "I" : "U";
                    break;
                case "wOtherCasino":
                case "wAgentCode":
                case "wCurrCode":
                case "wRollingYearAmt":
                case "wDetailValue":
                case "wDetailRemark":
                    ((GetEAgentMDOtherInfoResult)sender).RecordState = ((GetEAgentMDOtherInfoResult)sender).RecordState == "I" ? "I" : "U";
                    break;
                case "wFromYear":
                case "wFromMonth":
                    DateTime _startdate;
                    if (((GetEAgentMDOtherInfoResult)sender).wFromYear != null && ((GetEAgentMDOtherInfoResult)sender).wFromMonth != null) {
                        _startdate = new DateTime(Convert.ToInt32(((GetEAgentMDOtherInfoResult)sender).wFromYear),
                            Convert.ToInt32(((GetEAgentMDOtherInfoResult)sender).wFromMonth), 1);

                        ((GetEAgentMDOtherInfoResult)sender).wStartDateTime = _startdate;
                        ((GetEAgentMDOtherInfoResult)sender).RecordState = ((GetEAgentMDOtherInfoResult)sender).RecordState == "I" ? "I" : "U";
                    }
                    break;
                case "wToYear":
                case "wToMonth":
                    DateTime _enddate;
                    if (((GetEAgentMDOtherInfoResult)sender).wToYear != null && ((GetEAgentMDOtherInfoResult)sender).wToMonth != null) {
                        _enddate = new DateTime(Convert.ToInt32(((GetEAgentMDOtherInfoResult)sender).wToYear),
                            Convert.ToInt32(((GetEAgentMDOtherInfoResult)sender).wToMonth), 1);
                        ((GetEAgentMDOtherInfoResult)sender).wStartDateTime = _enddate;
                        ((GetEAgentMDOtherInfoResult)sender).RecordState = ((GetEAgentMDOtherInfoResult)sender).RecordState == "I" ? "I" : "U";
                    }
                    break;

            }

            SelectedOtherRolling = (GetEAgentMDOtherInfoResult)sender;
        }

        private void SelectedOtherCasino_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {


            switch (e.PropertyName) {
                case "wOtherComp":
                    if (((GetEAgentMDOtherInfoResult)sender).wOtherComp == "OTHER")
                        ((GetEAgentMDOtherInfoResult)sender).wIsEnableOtherCasino = true;
                    else {
                        ((GetEAgentMDOtherInfoResult)sender).wIsEnableOtherCasino = false;
                        ((GetEAgentMDOtherInfoResult)sender).wOtherCasino = "";
                    }

                     ((GetEAgentMDOtherInfoResult)sender).RecordState = ((GetEAgentMDOtherInfoResult)sender).RecordState == "I" ? "I" : "U";
                    break;
                case "wOtherCasino":
                case "wDetailRemark":
                case "wDetailValue":


                    ((GetEAgentMDOtherInfoResult)sender).RecordState = ((GetEAgentMDOtherInfoResult)sender).RecordState == "I" ? "I" : "U";
                    break;
                case "wFromYear":
                case "wFromMonth":
                    DateTime _startdate;
                    if (((GetEAgentMDOtherInfoResult)sender).wFromYear != null && ((GetEAgentMDOtherInfoResult)sender).wFromMonth != null) {
                        _startdate = new DateTime(Convert.ToInt32(((GetEAgentMDOtherInfoResult)sender).wFromYear),
                            Convert.ToInt32(((GetEAgentMDOtherInfoResult)sender).wFromMonth), 1);

                        ((GetEAgentMDOtherInfoResult)sender).wStartDateTime = _startdate;
                        ((GetEAgentMDOtherInfoResult)sender).RecordState = ((GetEAgentMDOtherInfoResult)sender).RecordState == "I" ? "I" : "U";
                    }
                    break;
                case "wToYear":
                case "wToMonth":
                    DateTime _enddate;
                    if (((GetEAgentMDOtherInfoResult)sender).wToYear != null && ((GetEAgentMDOtherInfoResult)sender).wToMonth != null) {
                        _enddate = new DateTime(Convert.ToInt32(((GetEAgentMDOtherInfoResult)sender).wToYear),
                            Convert.ToInt32(((GetEAgentMDOtherInfoResult)sender).wToMonth), 1);
                        ((GetEAgentMDOtherInfoResult)sender).wStartDateTime = _enddate;
                        ((GetEAgentMDOtherInfoResult)sender).RecordState = ((GetEAgentMDOtherInfoResult)sender).RecordState == "I" ? "I" : "U";
                    }
                    break;

            }

            SelectedOtherCasino = (GetEAgentMDOtherInfoResult)sender;
        }

        private void SelectedCasinoCredit_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {


            switch (e.PropertyName) {

                case "wOtherComp":
                    if (((GetEAgentMDOtherInfoResult)sender).wOtherComp == "OTHER")
                        ((GetEAgentMDOtherInfoResult)sender).wIsEnableOtherCasino = true;
                    else {
                        ((GetEAgentMDOtherInfoResult)sender).wIsEnableOtherCasino = false;
                        ((GetEAgentMDOtherInfoResult)sender).wOtherCasino = "";
                    }

                     ((GetEAgentMDOtherInfoResult)sender).RecordState = ((GetEAgentMDOtherInfoResult)sender).RecordState == "I" ? "I" : "U";
                    break;
                case "wOtherCasino":
                case "wCurrCode":
                case "wCreditAmt":
                case "wCapitalAmt":
                case "wOutstandingAmt":
                case "wCreditDay":
                case "wDetailValue":
                case "wDetailRemark":

                    ((GetEAgentMDOtherInfoResult)sender).RecordState = ((GetEAgentMDOtherInfoResult)sender).RecordState == "I" ? "I" : "U";
                    break;
                case "wFromYear":
                case "wFromMonth":
                    DateTime _startdate;
                    if (((GetEAgentMDOtherInfoResult)sender).wFromYear != null && ((GetEAgentMDOtherInfoResult)sender).wFromMonth != null) {
                        _startdate = new DateTime(Convert.ToInt32(((GetEAgentMDOtherInfoResult)sender).wFromYear),
                            Convert.ToInt32(((GetEAgentMDOtherInfoResult)sender).wFromMonth), 1);

                        ((GetEAgentMDOtherInfoResult)sender).wStartDateTime = _startdate;
                        ((GetEAgentMDOtherInfoResult)sender).RecordState = ((GetEAgentMDOtherInfoResult)sender).RecordState == "I" ? "I" : "U";
                    }
                    break;
                case "wToYear":
                case "wToMonth":
                    DateTime _enddate;
                    if (((GetEAgentMDOtherInfoResult)sender).wToYear != null && ((GetEAgentMDOtherInfoResult)sender).wToMonth != null) {
                        _enddate = new DateTime(Convert.ToInt32(((GetEAgentMDOtherInfoResult)sender).wToYear),
                            Convert.ToInt32(((GetEAgentMDOtherInfoResult)sender).wToMonth), 1);
                        ((GetEAgentMDOtherInfoResult)sender).wStartDateTime = _enddate;
                        ((GetEAgentMDOtherInfoResult)sender).RecordState = ((GetEAgentMDOtherInfoResult)sender).RecordState == "I" ? "I" : "U";
                    }
                    break;

            }

            SelectedCasinoCredit = (GetEAgentMDOtherInfoResult)sender;
        }

        //private void SelectedMeetCustomer_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {


        //    switch (e.PropertyName) {
        //        case "wAgentCode":
        //        case "wOtherComp":
        //        case "wCurrCode":
        //        case "wOperateTopAmt":
        //        case "wOperateAvgAmt":
        //        case "wCreditItem":
        //        case "wDetailValue":
        //        case "wDetailRemark":

        //            ((GetEAgentMDOtherInfoResult)sender).RecordState = ((GetEAgentMDOtherInfoResult)sender).RecordState == "I" ? "I" : "U";
        //            break;
        //        case "wFromYear":
        //        case "wFromMonth":
        //            DateTime _startdate;
        //            if (((GetEAgentMDOtherInfoResult)sender).wFromYear != null && ((GetEAgentMDOtherInfoResult)sender).wFromMonth != null) {
        //                _startdate = new DateTime(Convert.ToInt32(((GetEAgentMDOtherInfoResult)sender).wFromYear),
        //                    Convert.ToInt32(((GetEAgentMDOtherInfoResult)sender).wFromMonth), 1);

        //                ((GetEAgentMDOtherInfoResult)sender).wStartDateTime = _startdate;
        //                ((GetEAgentMDOtherInfoResult)sender).RecordState = ((GetEAgentMDOtherInfoResult)sender).RecordState == "I" ? "I" : "U";
        //            }
        //            break;
        //        case "wToYear":
        //        case "wToMonth":
        //            DateTime _enddate;
        //            if (((GetEAgentMDOtherInfoResult)sender).wToYear != null && ((GetEAgentMDOtherInfoResult)sender).wToMonth != null) {
        //                _enddate = new DateTime(Convert.ToInt32(((GetEAgentMDOtherInfoResult)sender).wToYear),
        //                    Convert.ToInt32(((GetEAgentMDOtherInfoResult)sender).wToMonth), 1);
        //                ((GetEAgentMDOtherInfoResult)sender).wStartDateTime = _enddate;
        //                ((GetEAgentMDOtherInfoResult)sender).RecordState = ((GetEAgentMDOtherInfoResult)sender).RecordState == "I" ? "I" : "U";
        //            }
        //            break;

        //    }

        //    SelectedMeetCustomer = (GetEAgentMDOtherInfoResult)sender;
        //}

        //private void SelectedDesc_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {


        //    switch (e.PropertyName) {
        //        case "wDetailRemark":

        //            ((GetEAgentMDOtherInfoResult)sender).RecordState = ((GetEAgentMDOtherInfoResult)sender).RecordState == "I" ? "I" : "U";
        //            break;

        //    }

        //    SelectedDesc = (GetEAgentMDOtherInfoResult)sender;
        //}

        private void GetEAgentMDInfoRst_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {


            //GetEAgentMDInfoRst.RecordState = ParamIn.bActionType == ActionType.INSERT ? "I" : "U";


            switch (e.PropertyName) {
                case "wIDNo":

                    if (curRefID == 0 && AllowEditIDNo) {
                        LoadGetEAgentLastRecord("", GetEAgentMDInfoRst.wIDNo);
                        AllowEditAgent = false;
                    }
                    //if (curRefID != 0 && string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn) && AllowEditIDNo) {
                    //    UcMDPhotoVM.wRefRID = curRefID;
                    //}
                    break;

            }
        }

        private void GetEAgentMDCompInfoRst_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {


            //GetEAgentMDCompInfoRst.RecordState = ParamIn.bActionType == ActionType.INSERT ? "I" : "U";
        }




        private void InitControl() {



            //UcDepartmentVM.SelectedDepartment = UcDepartmentVM.DepartmentResult.Where(x => x.Key == "DEVELOP").FirstOrDefault();
            //UcDepartmentVM.IsShowTeamMember = false;
            //UcDepartmentVM.IsShowDepartment = false;
            //UcDepartmentVM.IsShowTeam = true;
            //UcDepartmentVM.IsShowAllDepartment = false;
            //UcDepartmentVM.IsShowDepartmentLabel = false;
            //UcDepartmentVM.IsShowTeamLabel = false;
            //UcDepartmentVM.IsShowTeamMemberLabel = false;


            //foreach (var item in UcDepartmentVM.AllTeamMemberResult.Where(x => x.wDept == "DEVELOP").Select(i => new { i.wUsrRID, i.wCName }).Distinct()) {
            //    TeamFollowStaff.Add(new Option {
            //        KeyID = item.wUsrRID ?? 0,
            //        Title = item.wCName
            //    });
            //}
            // 


            //UcTeamMemberVM.SelectedDepartment = UcDepartmentVM.DepartmentResult.Where(x => x.Key == "DEVELOP").FirstOrDefault();
            //UcTeamMemberVM.IsShowTeamMember = true;
            //UcTeamMemberVM.IsShowDepartment = false;
            //UcTeamMemberVM.IsShowTeam = false;
            //UcTeamMemberVM.IsShowAllDepartment = false;
            //UcTeamMemberVM.IsShowDepartmentLabel = false;
            //UcTeamMemberVM.IsShowTeamLabel = false;
            //UcTeamMemberVM.IsShowTeamMemberLabel = false;


            LoadAgentLangLst();
            UcNationVM.LoadNationData(string.Empty, string.Empty, string.Empty, string.Empty);
            UcNationFixedAddressVM.LoadNationData(string.Empty, string.Empty, string.Empty, string.Empty);
            UcNationCompVM.LoadNationData(string.Empty, string.Empty, string.Empty, string.Empty);
        }

        private async void LoadAgentLangLst() {
            try {
                GetAgentLangRp _rp = await _repository.GetAgentLangAsync();
                if (_rp != null) {
                    if (_rp.msg == "OK") {
                        AgentLangList = new ObservableCollection<GetAgentLangResult>(_rp.wLst);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _rp.msg);
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        //private async void GetUsrByRowId(long pRowId) {

        //    try {
        //        GetUsr_ByRowIDRp _rp = await _repository.GetUsr_ByRowId(pRowId);
        //        if (_rp != null) {
        //            if (_rp.wLst != null) {
        //                FollowTel = _rp.wLst.wPrivateTelCountryCode + "-" + _rp.wLst.wPrivateTel;
        //                //FollowTitle = _rp.wLst.wTitle;
        //                FollowUsrId = _rp.wLst.wUsrId;
        //            } else {
        //                FollowTel = "";
        //                FollowTitle = "";
        //                FollowUsrId = "";
        //            }
        //        }
        //    } catch (Exception _ex) {
        //        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
        //    }
        //}



        private void OnAddTelCommand() {
            UcTelInputVM.AddData(new Base.BaseService.GetUsrSMSTel_ByAgentCodeInResult() { wDialCode = "86", wCountryCode = "CHN", wType = "", wAgentCodeIn = "", wSMSGrp = "TEL_GRP_TEL" });

        }

        private void OnAddUrgentTelCommand() {
            UcUrgentTelInputVM.AddData(new Base.BaseService.GetUsrSMSTel_ByAgentCodeInResult() { wDialCode = "86", wCountryCode = "CHN", wType = "", wAgentCodeIn = "", wSMSGrp = "TEL_GRP_TEL" });

        }

        private void OnUploadFileCommand(object pData) {
            OpenFileDialog _fileDialog = new OpenFileDialog();
            //_fileDialog.Filter = "Image files (*.jpg)|*.jpg";
            var ret = _fileDialog.ShowDialog();
            //if (ret != null && ret.Value) {

            //    _fs = File.OpenRead(_fileDialog.FileName);
            //    byte[] _bytes = File.ReadAllBytes(_fileDialog.FileName);//new byte[_fs.Length];
            //    wByteFile = _bytes;
            //    wFileName = Path.GetFileNameWithoutExtension(_fileDialog.FileName);
            //    wFileExtension = Path.GetExtension(_fileDialog.FileName);
            //    wFileExtension = wFileExtension.Trim('.');
            //    wFilePath = Path.GetFullPath(_fileDialog.FileName);
            //    isNewFile = true;
            //    var size = new FileInfo(_fileDialog.FileName).Length;


            //}
        }


        private async void LoadEAgentMDInfo(long pRefRID, string pAgentCodeIn, string pIDNo) {
            if (!string.IsNullOrEmpty(pAgentCodeIn)) {
                try {
                    GetEAgentMDInfoRp _rp = await _repository.GetEAgentMDInfoAsync(new GetEAgentMDInfoRt {
                        RowID = pRefRID,
                        AgentCodeIn = pAgentCodeIn,
                        IDNo = pIDNo,
                        IsNew = ParamIn.bActionType == ActionType.INSERT ? "Y" : "N"
                    });
                    if (_rp != null) {
                        if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                            //this.AgentDtlResult = _rp.wResult;
                            GetEAgentMDInfoRst = _rp.wLst.FirstOrDefault();

                            SetLinkAgentMD("Y");

                            if (ParamIn.bActionType == ActionType.INSERT) {
                                GetEAgentMDInfoRst.wAgentExperience = "";
                                GetEAgentMDInfoRst.wAccountBook = 'N';
                                GetEAgentMDInfoRst.wAccountBookRemark = "";
                                GetEAgentMDInfoRst.wFeature = "";
                                GetEAgentMDInfoRst.RecordState = "I";
                                GetEAgentMDInfoRst.wAgentCodeIn = pAgentCodeIn;

                            }

                            UcNationFixedAddressVM.LoadNationData(GetEAgentMDInfoRst.wNationality ?? "", GetEAgentMDInfoRst.wProvinceCode ?? "", GetEAgentMDInfoRst.wCityCode ?? "", GetEAgentMDInfoRst.wCountyCode ?? "");
                            //FollowTitle = GetEAgentMDInfoRst.wRole;
                            setCustomerCharacter(GetEAgentMDInfoRst.wCharacter);

                            //if (UcDepartmentVM.wTeamMemberRid == 0) {
                            //    UcDepartmentVM.wTeamRid = GetEAgentMDInfoRst.wTeamRid ?? 0;
                            //    UcTeamMemberVM.SelectedTeam = UcDepartmentVM.TeamResult.Where(x => x.RowID == GetEAgentMDInfoRst.wTeamRid).FirstOrDefault();
                            //    UcTeamMemberVM.SelectedTeamMember = UcTeamMemberVM.TeamMemberResult.Where(x => x.wUsrRID == GetEAgentMDInfoRst.wFollowBy).FirstOrDefault();
                            //    UcTeamMemberVM.wTeamMemberRid = GetEAgentMDInfoRst.wFollowBy ?? 0;
                            //}
                            AgentType = (string)(new OptionConverter().Convert(GetEAgentMDInfoRst.wAgentType, new AgentGamblersOptLst().GetType(), AgentGamblersOptLst.Options, null));
                            SelectedLoyaltyRatingItem = GetEAgentMDInfoRst.wLoyaltyRating == "" ? "" : GetEAgentMDInfoRst.wLoyaltyRating;
                            wFundSourceRemark = GetEAgentMDInfoRst.wFundSourceRemark;
                        }
                    }
                } catch (Exception _ex) {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
                }
            }
        }

        private async void LoadEAgentMDCompInfo(long pRefRID) {
            if (pRefRID != 0) {
                try {

                    GetEAgentMDCompInfoRp _rp = await _repository.GetEAgentMDCompInfoAsync(pRefRID);
                    if (_rp != null) {
                        if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                            //this.AgentDtlResult = _rp.wResult;
                            GetEAgentMDCompInfoRst = new DataList<GetEAgentMDCompInfoResult>(_rp.wLst.ToList());
                            //   UcNationCompVM.LoadNationData(GetEAgentMDCompInfoRst.Where().wNationality ?? "", GetEAgentMDCompInfoRst.wProvinceCode ?? "", GetEAgentMDCompInfoRst.wCityCode ?? "", GetEAgentMDCompInfoRst.wCountyCode ?? "");
                            //   wCompYears = DateTime.Now.Year - Convert.ToInt32(GetEAgentMDCompInfoRst.wEstablishment);

                        }
                    }
                } catch (Exception _ex) {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
                }
            }
        }

        private async void LoadEAgentMDOtherInfo(long pRefRID) {
            if (pRefRID != 0) {
                try {
                    GetEAgentMDOtherInfoRp _rp = await _repository.GetEAgentMDOtherInfoAsync(pRefRID);
                    if (_rp != null) {
                        if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                            //this.AgentDtlResult = _rp.wResult;
                            GetEAgentMDOtherInfoLst = _rp.wLst.ToList();
                            GetEAgentMDOtherInfoLst_Operate =
                                new DataList<GetEAgentMDOtherInfoResult>(_rp.wLst.Where(x => x.wCategory == "OPERATE"));
                            RaisePropertyChanged("GetEAgentMDOtherInfoLst_Operate");
                            GetEAgentMDOtherInfoLst_OtherRolling =
                                new DataList<GetEAgentMDOtherInfoResult>(_rp.wLst.Where(x => x.wCategory == "OTHERROLLING"));
                            RaisePropertyChanged("GetEAgentMDOtherInfoLst_OtherRolling");
                            GetEAgentMDOtherInfoLst_OtherCasino =
                                new DataList<GetEAgentMDOtherInfoResult>(_rp.wLst.Where(x => x.wCategory == "OTHERCASINO"));
                            RaisePropertyChanged("GetEAgentMDOtherInfoLst_OtherCasino");
                            GetEAgentMDOtherInfoLst_CasinoCredit =
                                new DataList<GetEAgentMDOtherInfoResult>(_rp.wLst.Where(x => x.wCategory == "CASINOCREDIT"));
                            RaisePropertyChanged("GetEAgentMDOtherInfoLst_CasinoCredit");
                            //GetEAgentMDOtherInfoLst_MeetHistory =
                            //    new DataList<GetEAgentMDOtherInfoResult>(_rp.wLst.Where(x => x.wCategory == "MEETHISTORY"));
                            //RaisePropertyChanged("GetEAgentMDOtherInfoLst_MeetHistory");
                            //GetEAgentMDOtherInfoLst_Desc =
                            //    new DataList<GetEAgentMDOtherInfoResult>(_rp.wLst.Where(x => x.wCategory == "DESC"));
                            //RaisePropertyChanged("GetEAgentMDOtherInfoLst_Desc");

                            //Apply1Rst = _rp.wLst.Where(x => x.wCategory == "APPLY" && x.wSeq == 1).FirstOrDefault();
                            //Apply2Rst = _rp.wLst.Where(x => x.wCategory == "APPLY" && x.wSeq == 2).FirstOrDefault();
                            //Apply3Rst = _rp.wLst.Where(x => x.wCategory == "APPLY" && x.wSeq == 3).FirstOrDefault();
                            //Apply4Rst = _rp.wLst.Where(x => x.wCategory == "APPLY" && x.wSeq == 4).FirstOrDefault();
                            //Apply5Rst = _rp.wLst.Where(x => x.wCategory == "APPLY" && x.wSeq == 5).FirstOrDefault();
                            //Apply6Rst = _rp.wLst.Where(x => x.wCategory == "APPLY" && x.wSeq == 6).FirstOrDefault();

                            //Apply1 = Apply1Rst.wDetailValue;
                            //Apply2 = Apply2Rst.wDetailValue;
                            //Apply3 = Apply3Rst.wDetailValue;
                            //Apply4 = Apply4Rst.wDetailValue;
                            //Apply5 = Apply5Rst.wDetailValue;
                            //Apply6 = Apply6Rst.wDetailValue;

                        }
                    }
                } catch (Exception _ex) {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
                }
            }
        }

        private async void LoadGetAgentMDTel(long pRefRID, string pType) {
            if (pRefRID != 0) {
                try {
                    GetAgentMDTelRp _rp = await _repository.GetAgentMDTelAsync(new GetAgentMDTelRt() {
                        RowID = pRefRID,
                        pType = pType

                    });
                    if (_rp != null) {
                        if (_rp.wLst != null && _rp.wLst.Count() > 0) {

                            GetAgentMDTel_Urgent = _rp.wLst.Where(x => x.wType == "URGENT").FirstOrDefault();
                            GetAgentMDTel_Comp = _rp.wLst.Where(x => x.wType == "COMP").FirstOrDefault();
                            GetAgentMDTel_Agent = _rp.wLst.Where(x => x.wType == "AGENT").FirstOrDefault();
                            //GetAgentMDTel_Urgent.wDialCode = GetAgentMDTel_Urgent.wCountryCode + "," + GetAgentMDTel_Urgent.wDialCode;
                            //GetAgentMDTel_Comp.wDialCode = GetAgentMDTel_Comp.wCountryCode + "," + GetAgentMDTel_Comp.wDialCode;

                            this.UrgentDialCode = GetAgentMDTel_Urgent.wCountryCode + "," + GetAgentMDTel_Urgent.wDialCode;
                            this.CompDialCode = GetAgentMDTel_Comp.wCountryCode + "," + GetAgentMDTel_Comp.wDialCode;
                            this.AgentDialCode = GetAgentMDTel_Agent.wCountryCode + "," + GetAgentMDTel_Agent.wDialCode;
                        }
                    }
                } catch (Exception _ex) {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
                }
            }
        }

        private async void LoadGetEAgentLastRecord(string pAgentCodeIn, string pIDNo) {

            try {
                GetEAgentLastRecordRp _rp = await _repository.GetEAgentLastRecordAsync(new GetEAgentLastRecordRt {
                    AgentCodeIn = pAgentCodeIn,
                    pIDNo = pIDNo

                });


                if (_rp != null) {
                    if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                        GetEAgentLastRecordResult _Lst = _rp.wLst.FirstOrDefault();
                        ParamIn.bActionType = ActionType.UPDATE;
                        ViewModelTitle = Lang.typeMDAGENTINFODTL_Core;
                        this.Set_CommandEnable(CommandLst.AddCommand, false);
                        curRefID = _Lst.RowID;
                        //UcDepartmentVM.SelectedTeam = UcDepartmentVM.TeamResult.Where(x => x.RowID == _Lst.wTeamRid).FirstOrDefault();
                        //UcDepartmentVM.wTeamRid = _Lst.wTeamRid;
                        //UcTeamMemberVM.SelectedTeam = UcDepartmentVM.TeamResult.Where(x => x.RowID == _Lst.wTeamRid).FirstOrDefault();
                        //UcTeamMemberVM.SelectedTeamMember = UcTeamMemberVM.TeamMemberResult.Where(x => x.wUsrRID == _Lst.wFollowBy).FirstOrDefault();
                        //UcTeamMemberVM.wTeamMemberRid = _Lst.wFollowBy;


                        //AgentLevel = (string)(new OptionConverter().Convert(_Lst.wAgentLevel, new AgentAccountTypeLst().GetType(), AgentAccountTypeLst.Options_All, null));
                        //AgentType = (string)(new OptionConverter().Convert(_Lst.wAgentType, new AgentGamblersOptLst().GetType(), AgentGamblersOptLst.Options, null));

                        //UcFollowDateVM.wDate = _Lst.wFollowDt;
                        //GetUsrByRowId(_Lst.wFollowBy);
                        //FollowUsrId = _Lst.wUsrId;
                        LoadEAgentMDInfo(_Lst.RowID, pAgentCodeIn, pIDNo);
                        LoadEAgentMDCompInfo(_Lst.RowID);
                        LoadEAgentMDOtherInfo(_Lst.RowID);
                        LoadGetAgentMDTel(_Lst.RowID, "");

                        UcMDPhotoVM.ClearPhoto();
                        UcMDPhotoVM.wRefRID = _Lst.RowID;

                        await System.Threading.Tasks.Task.Delay(2000);

                        if (UcMDPhotoVM.wPhoto == null) {
                            getAgentCodeInPhoto();
                        }

                        UcMDPhotoVM.title = "";

                    } else {

                        if (!string.IsNullOrEmpty(pAgentCodeIn)) {
                            LoadEAgentMDInfo(0, pAgentCodeIn, pIDNo);
                            getAgentCodeInPhoto();
                            UcMDPhotoVM.NewPhoto = true;
                        }

                        //UcFollowDateVM.wDate = DateTime.Now;
                    }
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }


        private void getAgentCodeInPhoto() {

            UcMDPhotoVM.ClearPhoto();
            UcMDPhotoVM.wCategory = FileCategory.AGENT.ToString();
            UcMDPhotoVM.wRefTable = "mAgent";
            UcMDPhotoVM.wRefRID = Convert.ToInt64(__ucAgentVM.wAgentCodeIn);
            UcMDPhotoVM.title = "";
        }



        //private async void Load_AgentMDDoc() {
        //    try {
        //        IsDocBusy = true;
        //        GetDocumentByRefRidRp _docRp = await _repository.GetDocumentByRefRid(new GetDocumentByRefRidRt() {
        //            pRefRID = curRefID,
        //            pCategory = FileCategory.AgentMD.ToString()
        //        });
        //        if (_docRp.msg == "OK") {
        //            AgentMDDocList = new DataList<GetDocumentByRefRidResult>();
        //            List<GetDocumentByRefRidResult> _lst = new List<GetDocumentByRefRidResult>(_docRp.wLst.ToList());

        //            AgentMDDocList = new DataList<GetDocumentByRefRidResult>(_lst);
        //            RaisePropertyChanged("AgentMDDocList");
        //        } else {
        //            AgentMDDocList = new DataList<GetDocumentByRefRidResult>();
        //            ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _docRp.msg);
        //        }
        //    } finally {
        //        IsDocBusy = false;
        //    }
        //}
        private void OnGetInfoByID() {

            if (curRefID == 0) {
                LoadGetEAgentLastRecord("", GetEAgentMDInfoRst.wIDNo);
                AllowEditAgent = false;
            }
        }
        private void setCustomerCharacter(string pDataStr) {
            CustCharaLst.ItemList.ForEach(e => e.IsSelected = false);
            CustCharaLst.SelectItemStr = string.Empty;

            if (!string.IsNullOrEmpty(pDataStr)) {
                string[] _str = pDataStr.Split(',');

                foreach (var item in _str) {
                    if (CustCharaLst.ItemList.Where(X => X.Key == item).Any())
                        CustCharaLst.ItemList.Where(X => X.Key == item).FirstOrDefault().IsSelected = true;

                }
                CustCharaLst.SelectItemStr = CustCharaLst.SetSelectItemStr();

            }
        }

        //private void OnChangeEstablishmentCommand() {
        //    int a = 0;
        //    if (int.TryParse(GetEAgentMDCompInfoRst.wEstablishment, out a))
        //        wCompYears = DateTime.Now.Year - Convert.ToInt32(GetEAgentMDCompInfoRst.wEstablishment);
        //}
        private ICommand _EditGrid;
        public ICommand EditGrid {
            get {
                if (_EditGrid == null) {
                    _EditGrid = new RelayCommand<object>((param) => EditData(param));
                }
                return _EditGrid;
            }
        }

        private void OnAddOtherLstCommand(string pCategory) {
            int MaxSeq = 0;
            switch (pCategory) {

                case "OPERATE":

                    if (GetEAgentMDOtherInfoLst_Operate.Count > 0)
                        MaxSeq = this.GetEAgentMDOtherInfoLst_Operate.Max(x => x.wSeq);

                    SelectedOperateRst = new GetEAgentMDOtherInfoResult() {
                        wStartDateTime = DateTime.Now,
                        wEndDateTime = DateTime.Now,
                        wFromYear = DateTime.Now.Year.ToString(),
                        wFromMonth = DateTime.Now.Month.ToString().Length == 1 ? "0" + DateTime.Now.Month.ToString() : DateTime.Now.Month.ToString(),
                        wToYear = DateTime.Now.Year.ToString(),
                        wToMonth = DateTime.Now.Month.ToString().Length == 1 ? "0" + DateTime.Now.Month.ToString() : DateTime.Now.Month.ToString(),
                        wOtherComp = "SUNCITY",
                        wCurrCode = "HKD",
                        RecordState = "I",
                        wOperateTopAmt = 0,
                        wOperateAvgAmt = 0,
                        wSeq = MaxSeq + 1,
                        wAgentCode = "",
                        wRollingYearAmt = 0,
                        wRefRID = curRefID,
                        wCreditAmt = 0,
                        wCapitalAmt = 0,
                        wCreditDate = DateTime.Now,
                        wCreditDay = 0,
                        wCreditItem = "",
                        wDetailRemark = "",
                        wDetailValue = "",
                        wFollowBy = 0,
                        wOutstandingAmt = 0,
                        RowID = 0,
                        wCategory = pCategory
                    };

                    GetEAgentMDOtherInfoLst_Operate.Add(SelectedOperateRst);

                    RaisePropertyChanged("GetEAgentMDOtherInfoLst_Operate");
                    break;

                case "OTHERROLLING":

                    if (GetEAgentMDOtherInfoLst_OtherRolling.Count > 0)
                        MaxSeq = this.GetEAgentMDOtherInfoLst_OtherRolling.Max(x => x.wSeq);

                    SelectedOtherRolling = new GetEAgentMDOtherInfoResult() {
                        wStartDateTime = DateTime.Now,
                        wEndDateTime = DateTime.Now,
                        wFromYear = DateTime.Now.Year.ToString(),
                        wFromMonth = DateTime.Now.Month.ToString().Length == 1 ? "0" + DateTime.Now.Month.ToString() : DateTime.Now.Month.ToString(),
                        wToYear = DateTime.Now.Year.ToString(),
                        wToMonth = DateTime.Now.Month.ToString().Length == 1 ? "0" + DateTime.Now.Month.ToString() : DateTime.Now.Month.ToString(),
                        wOtherComp = "SUNCITY",
                        wCurrCode = "HKD",
                        RecordState = "I",
                        wRollingYearAmt = 0,
                        wSeq = MaxSeq + 1,
                        RowID = 0,
                        wOutstandingAmt = 0,
                        wFollowBy = 0,
                        wCreditAmt = 0,
                        wCapitalAmt = 0,
                        wAgentCode = "",
                        wCreditDate = DateTime.Now,
                        wCreditDay = 0,
                        wCreditItem = "",
                        wDetailRemark = "",
                        wDetailValue = "",
                        wOperateAvgAmt = 0,
                        wOperateTopAmt = 0,
                        wRefRID = 0,
                        wCategory = pCategory
                    };

                    GetEAgentMDOtherInfoLst_OtherRolling.Add(SelectedOtherRolling);

                    RaisePropertyChanged("GetEAgentMDOtherInfoLst_OtherRolling");
                    break;

                case "OTHERCASINO":

                    if (GetEAgentMDOtherInfoLst_OtherCasino.Count > 0)
                        MaxSeq = this.GetEAgentMDOtherInfoLst_OtherCasino.Max(x => x.wSeq);

                    SelectedOtherCasino = new GetEAgentMDOtherInfoResult() {
                        wStartDateTime = DateTime.Now,
                        wEndDateTime = DateTime.Now,
                        wFromYear = DateTime.Now.Year.ToString(),
                        wFromMonth = DateTime.Now.Month.ToString().Length == 1 ? "0" + DateTime.Now.Month.ToString() : DateTime.Now.Month.ToString(),
                        wToYear = DateTime.Now.Year.ToString(),
                        wToMonth = DateTime.Now.Month.ToString().Length == 1 ? "0" + DateTime.Now.Month.ToString() : DateTime.Now.Month.ToString(),
                        wOtherComp = "SUNCITY",
                        wCurrCode = "HKD",
                        RecordState = "I",
                        wSeq = MaxSeq + 1,
                        RowID = 0,
                        wCategory = pCategory,
                        wRefRID = 0,
                        wOperateTopAmt = 0,
                        wOperateAvgAmt = 0,
                        wDetailValue = "",
                        wDetailRemark = "",
                        wCreditItem = "",
                        wCreditDay = 0,
                        wCreditDate = DateTime.Now,
                        wAgentCode = "",
                        wCreditAmt = 0,
                        wCapitalAmt = 0,
                        wFollowBy = 0,
                        wOutstandingAmt = 0,
                        wRollingYearAmt = 0
                    };

                    GetEAgentMDOtherInfoLst_OtherCasino.Add(SelectedOtherCasino);

                    RaisePropertyChanged("GetEAgentMDOtherInfoLst_OtherCasino");
                    break;

                case "CASINOCREDIT":
                    if (GetEAgentMDOtherInfoLst_CasinoCredit.Count > 0)
                        MaxSeq = this.GetEAgentMDOtherInfoLst_CasinoCredit.Max(x => x.wSeq);

                    SelectedCasinoCredit = new GetEAgentMDOtherInfoResult() {
                        wStartDateTime = DateTime.Now,
                        wEndDateTime = DateTime.Now,
                        wFromYear = DateTime.Now.Year.ToString(),
                        wFromMonth = DateTime.Now.Month.ToString().Length == 1 ? "0" + DateTime.Now.Month.ToString() : DateTime.Now.Month.ToString(),
                        wToYear = DateTime.Now.Year.ToString(),
                        wToMonth = DateTime.Now.Month.ToString().Length == 1 ? "0" + DateTime.Now.Month.ToString() : DateTime.Now.Month.ToString(),
                        wOtherComp = "SUNCITY",
                        wCurrCode = "HKD",
                        RecordState = "I",
                        wCreditAmt = 0,
                        wCapitalAmt = 0,
                        wCreditDay = 0,
                        wOutstandingAmt = 0,
                        wSeq = MaxSeq + 1,
                        RowID = 0,
                        wCategory = pCategory,
                        wRefRID = 0,
                        wOperateTopAmt = 0,
                        wOperateAvgAmt = 0,
                        wDetailValue = "",
                        wDetailRemark = "",
                        wCreditItem = "",
                        wCreditDate = DateTime.Now,
                        wAgentCode = "",
                        wFollowBy = 0,
                        wRollingYearAmt = 0,

                    };

                    GetEAgentMDOtherInfoLst_CasinoCredit.Add(SelectedCasinoCredit);

                    RaisePropertyChanged("GetEAgentMDOtherInfoLst_CasinoCredit");
                    break;
                    //case "MEETHISTORY":
                    //    if (GetEAgentMDOtherInfoLst_MeetHistory.Count > 0)
                    //        MaxSeq = this.GetEAgentMDOtherInfoLst_MeetHistory.Max(x => x.wSeq);

                    //    SelectedMeetCustomer = new GetEAgentMDOtherInfoResult() {
                    //        wStartDateTime = DateTime.Now,
                    //        wEndDateTime = DateTime.Now,
                    //        wFromYear = DateTime.Now.Year.ToString(),
                    //        wFromMonth = DateTime.Now.Month.ToString().Length == 1 ? "0" + DateTime.Now.Month.ToString() : DateTime.Now.Month.ToString(),
                    //        wToYear = DateTime.Now.Year.ToString(),
                    //        wToMonth = DateTime.Now.Month.ToString().Length == 1 ? "0" + DateTime.Now.Month.ToString() : DateTime.Now.Month.ToString(),
                    //        wCreditDate = DateTime.Now,
                    //        wCreditItem = "",
                    //        wDetailRemark = "",
                    //        wCurrCode = "HKD",
                    //        wCreditAmt = 0,
                    //        RecordState = "I",
                    //        wSeq = MaxSeq + 1,
                    //        RowID = 0,
                    //        wCategory = pCategory,
                    //        wRefRID = 0,
                    //        wOperateTopAmt = 0,
                    //        wOperateAvgAmt = 0,
                    //        wDetailValue = "",
                    //        wCreditDay = 0,
                    //        wAgentCode = "",
                    //        wFollowBy = 0,
                    //        wOutstandingAmt = 0,
                    //        wRollingYearAmt = 0,
                    //        wOtherComp = ""
                    //    };

                    //    GetEAgentMDOtherInfoLst_MeetHistory.Add(SelectedMeetCustomer);

                    //    RaisePropertyChanged("GetEAgentMDOtherInfoLst_MeetHistory");
                    //    break;
                    //case "DESC":
                    //    if (GetEAgentMDOtherInfoLst_Desc.Count > 0)
                    //        MaxSeq = this.GetEAgentMDOtherInfoLst_Desc.Max(x => x.wSeq);

                    //    SelectedDesc = new GetEAgentMDOtherInfoResult() {
                    //        RecordState = "I",
                    //        wSeq = MaxSeq + 1,
                    //        RowID = 0,
                    //        wCategory = pCategory,
                    //        wStartDateTime = DateTime.Now,
                    //        wEndDateTime = DateTime.Now,
                    //        wFromYear = DateTime.Now.Year.ToString(),
                    //        wFromMonth = DateTime.Now.Month.ToString().Length == 1 ? "0" + DateTime.Now.Month.ToString() : DateTime.Now.Month.ToString(),
                    //        wToYear = DateTime.Now.Year.ToString(),
                    //        wToMonth = DateTime.Now.Month.ToString().Length == 1 ? "0" + DateTime.Now.Month.ToString() : DateTime.Now.Month.ToString(),
                    //        wCreditDate = DateTime.Now,
                    //        wCreditItem = "",
                    //        wDetailRemark = "",
                    //        wCurrCode = "HKD",
                    //        wCreditAmt = 0,
                    //        wRefRID = 0,
                    //        wOperateTopAmt = 0,
                    //        wOperateAvgAmt = 0,
                    //        wDetailValue = "",
                    //        wCreditDay = 0,
                    //        wAgentCode = "",
                    //        wFollowBy = 0,
                    //        wOutstandingAmt = 0,
                    //        wRollingYearAmt = 0,
                    //        wOtherComp = ""
                    //    };

                    //    GetEAgentMDOtherInfoLst_Desc.Add(SelectedDesc);

                    //RaisePropertyChanged("GetEAgentMDOtherInfoLst_Desc");
                    //break;


            }
        }


        private void OnDelOperateCommand(object pObject) {
            GetEAgentMDOtherInfoResult _rst = (GetEAgentMDOtherInfoResult)pObject;

            if (_rst.RecordState != "I")
             //(from p in GetEAgentMDOtherInfoLst
             // where p.wSeq == _rst.wSeq && p.wCategory == "OPERATE" select p).ToList()
             //                .ForEach(x => x.RecordState = "D");
             {
                GetEAgentMDOtherInfoLst_Operate.Where(w => w.wSeq == _rst.wSeq).FirstOrDefault().RecordState = "D";
                DeleteAgentMDOtherInfoLst.Add(GetEAgentMDOtherInfoLst_Operate.Where(w => w.wSeq == _rst.wSeq).FirstOrDefault());
            }

            GetEAgentMDOtherInfoLst_Operate.Remove(GetEAgentMDOtherInfoLst_Operate.Where(w => w.wSeq == _rst.wSeq).FirstOrDefault());

            RaisePropertyChanged("GetEAgentMDOtherInfoLst_Operate");

        }


        private void OnDelOtherRollingCommand(object pObject) {
            GetEAgentMDOtherInfoResult _rst = (GetEAgentMDOtherInfoResult)pObject;

            if (_rst.RecordState != "I")
             //(from p in GetEAgentMDOtherInfoLst
             // where p.wSeq == _rst.wSeq && p.wCategory == "OTHERROLLING" select p).ToList()
             //                .ForEach(x => x.RecordState = "D");
             {
                GetEAgentMDOtherInfoLst_OtherRolling.Where(w => w.wSeq == _rst.wSeq).FirstOrDefault().RecordState = "D";
                DeleteAgentMDOtherInfoLst.Add(GetEAgentMDOtherInfoLst_OtherRolling.Where(w => w.wSeq == _rst.wSeq).FirstOrDefault());

            }

            GetEAgentMDOtherInfoLst_OtherRolling.Remove(GetEAgentMDOtherInfoLst_OtherRolling.Where(w => w.wSeq == _rst.wSeq).FirstOrDefault());

            RaisePropertyChanged("GetEAgentMDOtherInfoLst_OtherRolling");

        }

        private void OnDelOtherCasinoCommand(object pObject) {
            GetEAgentMDOtherInfoResult _rst = (GetEAgentMDOtherInfoResult)pObject;

            if (_rst.RecordState != "I")

            //(from p in GetEAgentMDOtherInfoLst
            // where p.wSeq == _rst.wSeq && p.wCategory == "OTHERCASINO" select p).ToList()
            //                .ForEach(x => x.RecordState = "D");
            {
                GetEAgentMDOtherInfoLst_OtherCasino.Where(w => w.wSeq == _rst.wSeq).FirstOrDefault().RecordState = "D";
                DeleteAgentMDOtherInfoLst.Add(GetEAgentMDOtherInfoLst_OtherCasino.Where(w => w.wSeq == _rst.wSeq).FirstOrDefault());
            }


            GetEAgentMDOtherInfoLst_OtherCasino.Remove(GetEAgentMDOtherInfoLst_OtherCasino.Where(w => w.wSeq == _rst.wSeq).FirstOrDefault());

            RaisePropertyChanged("GetEAgentMDOtherInfoLst_OtherCasino");

        }

        private void OnDelCasinoCreditCommand(object pObject) {
            GetEAgentMDOtherInfoResult _rst = (GetEAgentMDOtherInfoResult)pObject;

            if (_rst.RecordState != "I")
                //(from p in GetEAgentMDOtherInfoLst
                // where p.wSeq == _rst.wSeq && p.wCategory == "CASINOCREDIT" select p).ToList()
                //                .ForEach(x => x.RecordState = "D");
                {
                GetEAgentMDOtherInfoLst_CasinoCredit.Where(w => w.wSeq == _rst.wSeq).FirstOrDefault().RecordState = "D";
                DeleteAgentMDOtherInfoLst.Add(GetEAgentMDOtherInfoLst_CasinoCredit.Where(w => w.wSeq == _rst.wSeq).FirstOrDefault());
            }

            GetEAgentMDOtherInfoLst_CasinoCredit.Remove(GetEAgentMDOtherInfoLst_CasinoCredit.Where(w => w.wSeq == _rst.wSeq).FirstOrDefault());

            RaisePropertyChanged("GetEAgentMDOtherInfoLst_CasinoCredit");

        }


        private void OnDelCompInfoCommand(GetEAgentMDCompInfoResult pItem) {
            if (pItem.RecordState != "I") {
                pItem.RecordState = "D";
                DeleteEAgentMDCompInfoLst.Add(pItem);
            }
            GetEAgentMDCompInfoRst.Remove(pItem);
            RaisePropertyChanged("GetEAgentMDCompInfoRst");

        }



        //private void OnDelMeetHistoryCommand(object pObject) {
        //    GetEAgentMDOtherInfoResult _rst = (GetEAgentMDOtherInfoResult)pObject;

        //    if (_rst.RecordState != "I")
        //     //(from p in GetEAgentMDOtherInfoLst
        //     // where p.wSeq == _rst.wSeq && p.wCategory == "MEETHISTORY" select p).ToList()
        //     //                .ForEach(x => x.RecordState = "D");
        //     {
        //        GetEAgentMDOtherInfoLst_MeetHistory.Where(w => w.wSeq == _rst.wSeq).FirstOrDefault().RecordState = "D";
        //        DeleteAgentMDOtherInfoLst.Add(GetEAgentMDOtherInfoLst_MeetHistory.Where(w => w.wSeq == _rst.wSeq).FirstOrDefault());
        //    }

        //    GetEAgentMDOtherInfoLst_MeetHistory.Remove(GetEAgentMDOtherInfoLst_MeetHistory.Where(w => w.wSeq == _rst.wSeq).FirstOrDefault());

        //    RaisePropertyChanged("GetEAgentMDOtherInfoLst_MeetHistory");

        //}

        //private void OnDelDescCommand(object pObject) {
        //    GetEAgentMDOtherInfoResult _rst = (GetEAgentMDOtherInfoResult)pObject;

        //    if (_rst.RecordState != "I")
        //          //(from p in GetEAgentMDOtherInfoLst
        //          // where p.wSeq == _rst.wSeq && p.wCategory == "DESC" select p).ToList()
        //          //                .ForEach(x => x.RecordState = "D");
        //          {
        //        GetEAgentMDOtherInfoLst_Desc.Where(w => w.wSeq == _rst.wSeq).FirstOrDefault().RecordState = "D";
        //        DeleteAgentMDOtherInfoLst.Add(GetEAgentMDOtherInfoLst_Desc.Where(w => w.wSeq == _rst.wSeq).FirstOrDefault());
        //    }

        //    GetEAgentMDOtherInfoLst_Desc.Remove(GetEAgentMDOtherInfoLst_Desc.Where(w => w.wSeq == _rst.wSeq).FirstOrDefault());

        //    RaisePropertyChanged("GetEAgentMDOtherInfoLst_Desc");

        //}

        private void OnApproveCommand() {


            Check_ActionCodeProcess("APPROVE", new ModelBase() {

            }, ViewModelCode.MDAGENTINFODTL);


        }

        private void OnGetAgentMDInfoCommand() {
            //string _IDNo = GetEAgentMDInfoRst.wIDNo;

            SetLinkAgentMD("N");
            //OnGetInfoByID();

        }

        public override void Run_ApproveCommand() {

            //  SaveMDAgentFollowMovement();
            //if (ParamIn.bActionType == ActionType.UPDATE) {
            IsApprove = true;
            Run_SaveCommand();
            base.Run_ApproveCommand();

        }


        public override bool Before_SaveCommand() {

            GetEAgentMDOtherInfoLst.Clear();
            GetAgentMDTelLst.Clear();

            //if (UcDepartmentVM.SelectedTeam.RowID == 0) {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtTeam);
            //    return false;
            //}

            //if (UcTeamMemberVM.SelectedTeamMember.RowID == 0) {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtTeamMember);
            //    return false;
            //}


            //if (UcFollowDateVM.wDate == null) {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtFollowDate);
            //    return false;
            //}

            //if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtAgentCode);
            //    return false;
            //}


            if (string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn)) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtAgentCode);
                return false;
            }


            //if (AllowEditAgentInfo) {

            //    if (string.IsNullOrEmpty(GetEAgentMDInfoRst.wCName)) {
            //        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.global_txtName);
            //        return false;
            //    }

            //    if (string.IsNullOrEmpty(GetEAgentMDInfoRst.wNickName)) {
            //        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.txtNickName);
            //        return false;
            //    }

            //    if (string.IsNullOrEmpty(GetEAgentMDInfoRst.wSex.ToString())) {
            //        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.wSex);
            //        return false;
            //    }

            //    if (GetEAgentMDInfoRst.wBirthDate == null) {
            //        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.wBirthDate);
            //        return false;
            //    }

            //    if (string.IsNullOrEmpty(AgentDialCode)) {
            //        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtContactNo + Lang.txtDial);
            //        return false;

            //    }

            //    if (string.IsNullOrEmpty(GetAgentMDTel_Agent.wTel)) {
            //        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtContactNo + Lang.txtTel);
            //        return false;

            //    }

            //    if (string.IsNullOrEmpty(UcNationFixedAddressVM.EnteredCountry.wCountryCode)) {
            //        ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtFixedAddress + Lang.wNationality);
            //        return false;
            //    }

            //}

            //if (string.IsNullOrEmpty(Apply1)) {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.wCurrCName_AgentSummary + "1");
            //    return false;
            //}

            //if (string.IsNullOrEmpty(UrgentDialCode)) {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtUrgentContactNo + Lang.txtDial);
            //    return false;

            //}

            //if (string.IsNullOrEmpty(GetAgentMDTel_Urgent.wTel)) {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtUrgentContactNo + Lang.txtTel);
            //    return false;

            //}

            //if (string.IsNullOrEmpty(GetAgentMDTel_Urgent.wRelation)) {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtUrgentContactNo + Lang.txtRelation);
            //    return false;

            //}

            //if (string.IsNullOrEmpty(CustCharaLst.SelectItemStr)) {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtCharacter);
            //    return false;

            //}

            //if (string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wWorkInfo)) {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtWorkingStatus);
            //    return false;

            //}
            //if (string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wPosition)) {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.wPost);
            //    return false;
            //}

            //if (string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wCompName)) {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtCompany + Lang.txtQueryDisplayName);
            //    return false;
            //}


            //if (string.IsNullOrEmpty(UcNationCompVM.EnteredCountry.wCountryCode)) {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtCompRegisterNation);
            //    return false;
            //}

            //if (string.IsNullOrEmpty(CompDialCode)) {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtCompany + Lang.txtDial);
            //    return false;

            //}

            //if (string.IsNullOrEmpty(GetAgentMDTel_Comp.wTel)) {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.txtCompany + Lang.txtTel);
            //    return false;

            //}

            int a = 0;
            //if (string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wEstablishment) || !int.TryParse(GetEAgentMDCompInfoRst.wEstablishment, out a)) {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.txtEstablishment);
            //    return false;
            //}
            //if (string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wIsListed.ToString())) {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtListedCompany);
            //    return false;
            //}

            //if (string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wCompAsset)) {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtFinancialStatus);
            //    return false;
            //}

            //if (string.IsNullOrEmpty(GetEAgentMDCompInfoRst.wHasAssetCert.ToString())) {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtProofAssets);
            //    return false;
            //}

            //if (!int.TryParse(GetEAgentMDCompInfoRst.wEstablishment, out a)) {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.txtEstablishment);
            //    return false;
            //}



            //if (string.IsNullOrEmpty(GetEAgentMDInfoRst.wAgentExperience)) {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtIntermediaryGamingYears);
            //    return false;
            //}

            //if (GetEAgentMDOtherInfoLst_MeetHistory.Count() == 0) {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtMeetCustomerHistory);
            //    return false;
            //}

            //if (GetEAgentMDOtherInfoLst_Desc.Count() == 0) {
            //    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtPart8_RecommendDesc);
            //    return false;
            //}

            if (string.IsNullOrEmpty(SelectedLoyaltyRatingItem) && (AgentTypeIdentityLstResult.wAgentIdentity.ToLower().Contains("share") || AgentTypeIdentityLstResult.wAgentIdentity.ToLower().Contains("agent"))) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtPart4_LoyaltyRating);
                return false;
            }

            if (string.IsNullOrEmpty(wFundSourceRemark)) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + Lang.msgInfoPlsInput + Lang.txtPart5_FundFlowSource);
                return false;
            }

            GetEAgentMDOtherInfoLst.AddRange(DeleteAgentMDOtherInfoLst);
            string _character = "";
            foreach (var item in CustCharaLst.ItemList.Where(x => x.IsSelected == true)) {
                string _strchar = _character == "" ? item.Key : "," + item.Key;
                _character = _character + _strchar;
            }
            GetEAgentMDInfoRst.wCharacter = _character;

            GetEAgentMDInfoRst.wNationality = UcNationFixedAddressVM.EnteredCountry.wCountryCode;
            GetEAgentMDInfoRst.wProvinceCode = UcNationFixedAddressVM.EnteredProvince.wCountryCode;
            GetEAgentMDInfoRst.wCityCode = UcNationFixedAddressVM.EnteredCity.wCountryCode;
            GetEAgentMDInfoRst.wCountyCode = UcNationFixedAddressVM.EnteredCounty.wCountryCode;
            GetEAgentMDInfoRst.wLoyaltyRating = SelectedLoyaltyRatingItem;
            GetEAgentMDInfoRst.wFundSourceRemark = wFundSourceRemark;

            //GetEAgentMDCompInfoRst.wCompNationality = UcNationCompVM.EnteredCountry.wCountryCode;
            //GetEAgentMDCompInfoRst.wNationality = UcNationCompVM.EnteredCountry.wCountryCode;
            //GetEAgentMDCompInfoRst.wProvinceCode = UcNationCompVM.EnteredProvince.wCountryCode;
            //GetEAgentMDCompInfoRst.wCityCode = UcNationCompVM.EnteredCity.wCountryCode;
            //GetEAgentMDCompInfoRst.wCountyCode = UcNationCompVM.EnteredCounty.wCountryCode;

            // GetUpdateOtherList();

            return base.Before_SaveCommand();
        }


        private void GetUpdateTelLst(string pRecordState) {
            //GetAgentMDTelLst
            if (ParamIn.bActionType == ActionType.UPDATE) {
                GetAgentMDTel_Urgent.RecordState = pRecordState;
                // GetAgentMDTel_Comp.RecordState = pRecordState;
                GetAgentMDTel_Agent.RecordState = pRecordState;
            } else {
                GetAgentMDTel_Urgent.RowID = 0;
                GetAgentMDTel_Urgent.wRefRID = 0;
                GetAgentMDTel_Urgent.RecordState = pRecordState;
                //GetAgentMDTel_Comp.wRefRID = 0;
                //GetAgentMDTel_Comp.RowID = 0;
                //GetAgentMDTel_Comp.RecordState = pRecordState;
                GetAgentMDTel_Agent.wRefRID = 0;
                GetAgentMDTel_Agent.RowID = 0;
                GetAgentMDTel_Agent.RecordState = pRecordState;
            }

            if (!string.IsNullOrEmpty(UrgentDialCode)) {
                string[] _urgentDial = UrgentDialCode.Split(',');

                GetAgentMDTel_Urgent.wCountryCode = _urgentDial[0];
                if (_urgentDial.Count() == 1)
                    GetAgentMDTel_Urgent.wDialCode = _urgentDial[0];
                else
                    GetAgentMDTel_Urgent.wDialCode = _urgentDial[1];
            }

            if (!string.IsNullOrEmpty(CompDialCode)) {
                string[] _CompDial = CompDialCode.Split(',');
                GetAgentMDTel_Comp.wCountryCode = _CompDial[0];


                if (_CompDial.Count() == 1)
                    GetAgentMDTel_Comp.wDialCode = _CompDial[0];
                else
                    GetAgentMDTel_Comp.wDialCode = _CompDial[1];
                if (!string.IsNullOrEmpty(AgentDialCode)) {
                    string[] _AgentDial = AgentDialCode.Split(',');
                    GetAgentMDTel_Agent.wCountryCode = _AgentDial[0];
                    if (_CompDial.Count() == 1)
                        GetAgentMDTel_Agent.wDialCode = _AgentDial[0];
                    else
                        GetAgentMDTel_Agent.wDialCode = _AgentDial[1];
                }
            }
            GetAgentMDTelLst.Add(GetAgentMDTel_Urgent);
            // GetAgentMDTelLst.Add(GetAgentMDTel_Comp);
            GetAgentMDTelLst.Add(GetAgentMDTel_Agent);


        }

        private void GetUpdateOtherList(string pRecordState) {

            if (pRecordState != "I") {
                //Apply1Rst.RecordState = pRecordState;
                //Apply2Rst.RecordState = pRecordState;
                //Apply3Rst.RecordState = pRecordState;
                //Apply4Rst.RecordState = pRecordState;
                //Apply5Rst.RecordState = pRecordState;
                //Apply6Rst.RecordState = pRecordState;

            } else {
                //Apply1Rst.RowID = 0;
                //Apply1Rst.wRefRID = 0;
                //Apply2Rst.RowID = 0;
                //Apply2Rst.wRefRID = 0;
                //Apply3Rst.RowID = 0;
                //Apply3Rst.wRefRID = 0;
                //Apply4Rst.RowID = 0;
                //Apply4Rst.wRefRID = 0;
                //Apply5Rst.RowID = 0;
                //Apply5Rst.wRefRID = 0;
                //Apply6Rst.RowID = 0;
                //Apply6Rst.wRefRID = 0;

                //Apply1Rst.RecordState = pRecordState;
                //Apply2Rst.RecordState = pRecordState;
                //Apply3Rst.RecordState = pRecordState;
                //Apply4Rst.RecordState = pRecordState;
                //Apply5Rst.RecordState = pRecordState;
                //Apply6Rst.RecordState = pRecordState;

                (from p in GetEAgentMDOtherInfoLst_Operate
                 select p).ToList().ForEach(x => x.RecordState = pRecordState);

                (from p in GetEAgentMDOtherInfoLst_OtherRolling
                 select p).ToList().ForEach(x => x.RecordState = pRecordState);

                (from p in GetEAgentMDOtherInfoLst_OtherCasino
                 select p).ToList().ForEach(x => x.RecordState = pRecordState);

                (from p in GetEAgentMDOtherInfoLst_CasinoCredit
                 select p).ToList().ForEach(x => x.RecordState = pRecordState);

                //(from p in GetEAgentMDOtherInfoLst_MeetHistory
                // select p).ToList().ForEach(x => x.RecordState = pRecordState);

                //(from p in GetEAgentMDOtherInfoLst_Desc
                // select p).ToList().ForEach(x => x.RecordState = pRecordState);

                UcMDPhotoVM.NewPhoto = true;
            }

            //Apply1Rst.wDetailValue = Apply1;
            //Apply2Rst.wDetailValue = Apply2;
            //Apply3Rst.wDetailValue = Apply3;
            //Apply4Rst.wDetailValue = Apply4;
            //Apply5Rst.wDetailValue = Apply5;
            //Apply6Rst.wDetailValue = Apply6;

            //this.GetEAgentMDOtherInfoLst.Add(Apply1Rst);
            //this.GetEAgentMDOtherInfoLst.Add(Apply2Rst);
            //this.GetEAgentMDOtherInfoLst.Add(Apply3Rst);
            //this.GetEAgentMDOtherInfoLst.Add(Apply4Rst);
            //this.GetEAgentMDOtherInfoLst.Add(Apply5Rst);
            //this.GetEAgentMDOtherInfoLst.Add(Apply6Rst);

            this.GetEAgentMDOtherInfoLst.AddRange(GetEAgentMDOtherInfoLst_Operate.GetChange());
            this.GetEAgentMDOtherInfoLst.AddRange(GetEAgentMDOtherInfoLst_OtherRolling.GetChange());
            this.GetEAgentMDOtherInfoLst.AddRange(GetEAgentMDOtherInfoLst_OtherCasino.GetChange());
            this.GetEAgentMDOtherInfoLst.AddRange(GetEAgentMDOtherInfoLst_CasinoCredit.GetChange());
            //this.GetEAgentMDOtherInfoLst.AddRange(GetEAgentMDOtherInfoLst_MeetHistory.GetChange());
            //this.GetEAgentMDOtherInfoLst.AddRange(GetEAgentMDOtherInfoLst_Desc.GetChange());


            //if (GetEAgentMDOtherInfoLst_Operate.Count() > 0) {
            //    foreach (var item in GetEAgentMDOtherInfoLst_Operate.Where(x => x.RecordState != "N")) {
            //        if (ParamIn.bActionType == ActionType.INSERT) {
            //            item.wRefRID = 0;
            //            item.RowID = 0;

            //        }
            //        this.GetEAgentMDOtherInfoLst.Add(item);
            //    }
            //}

            //if (GetEAgentMDOtherInfoLst_OtherRolling.Count > 0) {
            //    foreach (var item in GetEAgentMDOtherInfoLst_OtherRolling.Where(x => x.RecordState != "N")) {
            //        if (ParamIn.bActionType == ActionType.INSERT) {
            //            item.wRefRID = 0;
            //            item.RowID = 0;
            //        }
            //        this.GetEAgentMDOtherInfoLst.Add(item);
            //    }
            //}

            //if (GetEAgentMDOtherInfoLst_OtherCasino.Count > 0) {
            //    foreach (var item in GetEAgentMDOtherInfoLst_OtherCasino.Where(x => x.RecordState != "N")) {
            //        if (ParamIn.bActionType == ActionType.INSERT) {
            //            item.wRefRID = 0;
            //            item.RowID = 0;
            //        }
            //        this.GetEAgentMDOtherInfoLst.Add(item);
            //    }
            //}

            //if (GetEAgentMDOtherInfoLst_CasinoCredit.Count > 0) {
            //    foreach (var item in GetEAgentMDOtherInfoLst_CasinoCredit.Where(x => x.RecordState != "N")) {
            //        if (ParamIn.bActionType == ActionType.INSERT) {
            //            item.wRefRID = 0;
            //            item.RowID = 0;
            //        }
            //        this.GetEAgentMDOtherInfoLst.Add(item);
            //    }
            //}

            //if (GetEAgentMDOtherInfoLst_MeetHistory.Count > 0) {
            //    foreach (var item in GetEAgentMDOtherInfoLst_MeetHistory.Where(x => x.RecordState != "N")) {
            //        if (ParamIn.bActionType == ActionType.INSERT) {
            //            item.wRefRID = 0;
            //            item.RowID = 0;
            //        }
            //        this.GetEAgentMDOtherInfoLst.Add(item);
            //    }
            //}

            //if (GetEAgentMDOtherInfoLst_Desc.Count > 0) {
            //    foreach (var item in GetEAgentMDOtherInfoLst_Desc.Where(x => x.RecordState != "N")) {
            //        if (ParamIn.bActionType == ActionType.INSERT) {
            //            item.wRefRID = 0;
            //            item.RowID = 0;
            //        }
            //        this.GetEAgentMDOtherInfoLst.Add(item);
            //    }
            //}

        }

        public override void Run_DelCommand() {
            SaveData(ActionType.DELETE);

            base.Run_DelCommand();
        }

        public override void Run_SaveCommand() {
            _ActionType = ParamIn.bActionType == ActionType.INSERT ? 'I' : 'U';
            //  SaveMDAgentFollowMovement();
            SaveData(ParamIn.bActionType);
            base.Run_SaveCommand();
        }

        private async void SaveData(ActionType pActionType) {

            try {
                string _RecordState = "N";
                if (pActionType == ActionType.INSERT)
                    _RecordState = "I";
                else if (pActionType == ActionType.UPDATE)
                    _RecordState = "U";
                else if (pActionType == ActionType.DELETE)
                    _RecordState = "D";


                GetUpdateTelLst(_RecordState);
                GetUpdateOtherList(_RecordState);

                List<eAgentMDModel> _MDLst = new List<eAgentMDModel>();
                List<GetEAgentMDInfoResult> _MDInfoLst = new List<GetEAgentMDInfoResult>();
                List<GetEAgentMDCompInfoResult> _CompLst = new List<GetEAgentMDCompInfoResult>();

                //MD INFO

                long _auth = 0;
                if (IsApprove)
                    _auth = UpdateUserRid ?? 0;
                else if (pActionType == ActionType.INSERT)
                    _auth = 0;
                else
                    _auth = curAuth;

                eAgentMDModel _md = new eAgentMDModel() {
                    RowID = pActionType == ActionType.INSERT ? 0 : curRefID,
                    wRefNo = "",
                    wAgentCodeIn = string.IsNullOrEmpty(this.UcAgentVM.wAgentCodeIn) ? "" : this.UcAgentVM.wAgentCodeIn,
                    //wDeptRid = UcTeamMemberVM.SelectedTeam.wDeptRID,
                    //wTeamRid = UcTeamMemberVM.SelectedTeam.RowID,
                    //wFollowBy = UcTeamMemberVM.SelectedTeamMember.wUsrRID ?? 0,
                    wDeptRid = 0,
                    wTeamRid = 0,
                    wFollowBy = 0,
                    wCurDateTime = DateTime.Now,
                    wAuthBy = _auth,
                    wAuthDt = DateTime.Now,
                    wEditCount = wEditCount,
                    //wFollowDt = UcFollowDateVM.wDateTime ?? DateTime.Now,
                    wFollowDt = DateTime.Now,
                    wStatus = 'C',
                    wUpdBy = UpdateUserRid ?? 0,
                    wUpdDt = DateTime.Now,
                    wIDNo = GetEAgentMDInfoRst.wIDNo,
                    RecordState = _RecordState


                };

                _MDLst.Add(_md);

                if (pActionType == ActionType.INSERT) {
                    GetEAgentMDInfoRst.RowID = 0;
                    GetEAgentMDInfoRst.wRefRID = 0;

                    //  GetEAgentMDCompInfoRst.RowID = 0;
                    //  GetEAgentMDCompInfoRst.wRefRID = 0;

                }
                //GetEAgentMDCompInfoRst.RecordState = _RecordState;
                GetEAgentMDInfoRst.RecordState = _RecordState;
                DataList<GetEAgentMDCompInfoResult> _AllAgentMDCompInfoRst = new DataList<GetEAgentMDCompInfoResult>();
                _AllAgentMDCompInfoRst.AddRange(GetEAgentMDCompInfoRst.Where(x => x.RecordState != "N"));
                _AllAgentMDCompInfoRst.AddRange(DeleteEAgentMDCompInfoLst);
                _AllAgentMDCompInfoRst.ForEach(s => s.wUpdBy = UpdateUserRid ?? 0);
                _AllAgentMDCompInfoRst.ForEach(s => s.wUpdDt = DateTime.UtcNow.AddHours(8));
                _MDInfoLst.Add(GetEAgentMDInfoRst);
                //_CompLst.Add(GetEAgentMDCompInfoRst);




                SetProcessEAgentMDRt _rt = new SetProcessEAgentMDRt() {
                    pMDData = _MDLst.ToArray(),
                    pMDInfoData = _MDInfoLst.ToArray(),
                    pCompData = _AllAgentMDCompInfoRst.ToArray(),
                    pOtherData = GetEAgentMDOtherInfoLst.ToArray(),
                    pTelData = GetAgentMDTelLst.ToArray(),
                    pUpdBy = UpdateUserRid ?? 0,
                    bActionType = Convert.ToChar(_RecordState),
                    bMainCompNo = LoginInfo.wCompNo
                };

                SetProcessEAgentMDRp _rp = await _repository.SetProcessEAgentMDAsync(_rt);
                if (_rp != null) {
                    if (_rp.msg == "OK") {

                        if (UcMDPhotoVM.NewPhoto == true && UcMDPhotoVM.wBytePhoto != null) {
                            UcMDPhotoVM.wCategory = FileCategory.AgentMD.ToString();
                            UcMDPhotoVM.wRefTable = "eAgentMD";
                            UcMDPhotoVM.SaveFile(_rp.wResult.RowID.ToString(), UpdateUserRid);
                        }
                        DeleteAgentMDOtherInfoLst.Clear();
                        DeleteEAgentMDCompInfoLst.Clear();
                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                        Run_CloseCommand(PopupResultType.Success);
                    } else {
                        //GetAgentMDTel_Urgent.wDialCode = GetAgentMDTel_Urgent.wCountryCode + "," + GetAgentMDTel_Urgent.wDialCode;
                        //GetAgentMDTel_Comp.wDialCode = GetAgentMDTel_Comp.wCountryCode + "," + GetAgentMDTel_Comp.wDialCode;
                        ShowMessage(DialogType.Information, _rp.msg);
                    }

                }




            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        public override bool Before_ExportCommand() {

            SearchStr = "";
            SearchStr = curRefID.ToString();
            return base.Before_ExportCommand();
        }

        public override void Run_ExportCommand() {
            ExcelReport();
            base.Run_ExportCommand();
        }

        private void ExcelReport() {

            string strExtend = string.Format("pReport={0}&pRefNo={1}&pIsPDF={2}&pUsrID={3}",
                                             "MDAGENTINFO", "", "N", UpdateUserRid);

            Call_ExcelExport(strExtend, base.FunctionCd);
        }



        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            IsBusy = true;
            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await _repository.GetExcelExport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0)
                            throw new CustomException(Lang.global_msgNoRecord);
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.EXCEL, 0);
                    } else {
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg + _grp.msgInfo);
                    }

                } else {
                }
            } catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
            }
        }


        public override bool Before_PrintCommand() {
            SearchStr = "";
            SearchStr = curRefID.ToString();
            return base.Before_PrintCommand();
        }

        public override void Run_PrintCommand() {
            string strExtend = string.Format("pReport={0}&pRefNo={1}&pIsPDF={2}&pUsrID={3}",
                                             "MDAGENTINFO", "", "Y", LoginInfo.wUserId);
            Call_ActiveReport(strExtend, base.FunctionCd, Lang.RptMDAGENTINFODTL);
            base.Run_PrintCommand();
        }



        private async void Call_ActiveReport(string pParam, string pFunctionCd = null, string pReportName = "", int filterRowNumber = 0) {
            GetActiveRptRp _grp = new GetActiveRptRp();
            string _taskKey = Variable.Get_IncrementTaskKey("Report");
            bool _isNoData = false;
            IsBusy = true;

            try {
                GenAccessTokenRp _rp = await _repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    SetTaskInProgress(true, "Pdf", _taskKey, pReportName, true, null, "", "", null);
                    _grp = await _repository.GetActiveReport(_rp.bToken);
                    if (_grp.msg == "OK") {
                        if (_grp.pData == null || _grp.pData.Length == 0) {
                            _isNoData = true;
                            throw new CustomException(Lang.global_msgNoRecord);
                        }
                        Open_Files(_grp.pData, pFunctionCd, ExportFileType.PDF, 0);
                    } else {
                        _isNoData = true;
                        ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _grp.msg + _grp.msgInfo);
                    }
                } else {
                    //AppMessages.StatusMessage.Send(new StatusChangeMessage() { Message = _rp.msg });
                }
            } catch (CustomException _ce) {
                ShowMessage(_ce.dialogType, _ce.Message);
            } catch (Exception ex) {
                throw ex;
            } finally {
                IsBusy = false;
                bool _isShowMsg = (_isNoData) ? false : true;
                bool _isRemoveProgress = (_isNoData) ? true : false;
                SetTaskInProgress(false, "Pdf", _taskKey, pReportName, true, new ModelBase() { bData = _grp.pData, bFunctionCd = pFunctionCd, bActionType = ActionType.PRINT }, "RollsMary.Report.dll", "RollsMary.Report.View.ReportOperationView", null, _isRemoveProgress, _isShowMsg);
            }
        }
        private void OnDownLoadAgentDocCommand(GetDocumentByRefRidResult param) {
            //DownLoadAgentDoc(param);
            Check_ActionCodeProcess("EXPORT", new ModelBase() { bData = param }, ViewModelCode.POPUPUPLOADFILE);
        }

        private void OnDeleteAgentDocCommand(GetDocumentByRefRidResult doc) {
            if (doc.wType != "OTHER")
                Check_ActionCodeProcess("DELETE", new ModelBase() { bData = doc }, ViewModelCode.UCPHOTOENLARGE);
            else

                Check_ActionCodeProcess("DELETE", new UploadFileModel() {
                    RowID = doc.RowID,
                    wRefRID = curRefID.ToString(),
                    wCategory = FileCategory.AgentMD.ToString(),
                    wRefTable = "eAgentMD",
                    bActionType = ActionType.DELETE,
                    bData = doc
                }, ViewModelCode.POPUPUPLOADFILE);
        }

        private void OnAddNewAgentDocCommand() {
            try {
                if (curRefID != 0) {
                    Check_ActionCodeProcess("UPDATE", new UploadFileModel() {
                        wRefRID = curRefID.ToString(),
                        wCategory = FileCategory.AgentMD.ToString(),
                        wRefTable = "eAgentMD",
                        pShowType = FileType.DOC,
                        bActionType = ActionType.INSERT
                    }, ViewModelCode.POPUPUPLOADFILE);
                }
            } catch (Exception _ex) {
                ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case ViewModelCode.POPUPUPLOADFILE:
                    if (pActionType == "DELETE") {
                        DeleteAgentDoc(pParam.bData);
                    } else if (pActionType == "EXPORT") {
                        DownLoadAgentDoc(pParam.bData);
                    } else {
                        CreatePopup("RollsMary.Base.dll", "RollsMary.Base.View.Popup.PopupUploadFileView", ViewModelCode.POPUPUPLOADFILE, pParam, true, pParam.bActionType, true, false);
                    }
                    break;

            }
        }

        private async void DeleteAgentDoc(object bData) {
            var obj = bData as GetDocumentByRefRidResult;
            var rp = await _repository.SetDocumentAsync(new SetDocument_MarketingRt() {
                pDocumentModel = new GetDocumentResult[] { new GetDocumentResult() { RowID = obj.RowID, wStatus = obj.wStatus } },
                bActionType = 'D',
                bMainCompNo = LoginInfo.wCompMainNo
            });
            if (rp.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgDelSuccess);
                //Load_AgentMDDoc();
            } else {
                ShowMessage(DialogType.Error, rp.msg);
            }
        }

        private void DownLoadAgentDoc(object bData) {
            var obj = bData as GetDocumentByRefRidResult;
            if (obj != null && obj.wFileData != null && obj.wFileData.Bytes.Length > 0) {
                var dialog = new SaveFileDialog {
                    FileName = obj.wDocName,
                    DefaultExt = "." + obj.wDocExt,
                    Filter = string.Format("{0}|*.{0}|{1} (*.*)|*.*", obj.wDocExt, Lang.txtAllFiles),
                    FilterIndex = 1
                };
                if (dialog.ShowDialog() ?? false) {
                    try {
                        MemoryStream _ms = new MemoryStream();
                        var _imgExtLst = new List<string> { "jpg", "jpeg", "gif", "png" };

                        if (_imgExtLst.Contains(Convert.ToString(obj.wDocExt).ToLower())) {
                            BitmapSource bitmap = (BitmapSource)new ImageSourceConverter().ConvertFrom(obj.wFileData.Bytes);

                            _ms = new MemoryStream();
                            JpegBitmapEncoder encoder = new JpegBitmapEncoder();
                            encoder.Frames.Add(BitmapFrame.Create(Utils.AddWatermark(bitmap, LoginInfo.wUserId, null)));
                            encoder.Save(_ms);
                        } else {
                            _ms = new MemoryStream(obj.wFileData.Bytes);

                        }

                        using (var stream = dialog.OpenFile()) {
                            var writer = new BinaryWriter(stream);
                            writer.Write(_ms.ToArray());
                        }

                        ShowMessage(DialogType.Information, Lang.global_msgSuccess);

                    } catch (Exception ex) {
                        ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + ex.Message);
                    }
                }
            }
        }
        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            base.OnChild_Closed(pFunctionCd, pRtnType, pRtn);
            if (pRtnType == PopupResultType.Success) {
                if (pFunctionCd == ViewModelCode.POPUPMDAGENTCOMPINFO) {
                    if (pRtn.bData is GetEAgentMDCompInfoResult) {
                        GetEAgentMDCompInfoResult _data = (GetEAgentMDCompInfoResult)pRtn.bData;

                        if (string.IsNullOrEmpty(_data.wBusinessType)) {
                            ShowMessage(DialogType.Caution, Lang.global_msgFail + "\r\n" + Lang.statusPlsSelect + Lang.txtJobType);
                            return;
                        }

                        if (pRtn.bActionType == ActionType.INSERT) {
                            GetEAgentMDCompInfoRst.Add(_data);
                        } else {
                            GetEAgentMDCompInfoResult _oldData = GetEAgentMDCompInfoRst.Where(x => x.RowID == _data.RowID).FirstOrDefault();
                            _oldData.wListedNo = !string.IsNullOrEmpty(_data.wListedNo) ? _data.wListedNo : "";
                            _oldData.wIsListed = _data.wIsListed;
                            _oldData.wBlock = !string.IsNullOrEmpty(_data.wBlock) ? _data.wBlock : "";
                            _oldData.wBuilding = !string.IsNullOrEmpty(_data.wBuilding) ? _data.wBuilding : "";
                            _oldData.wBusiness = !string.IsNullOrEmpty(_data.wBusiness) ? _data.wBusiness : "";
                            _oldData.wCityCode = !string.IsNullOrEmpty(_data.wCityCode) ? _data.wCityCode : "";
                            _oldData.wCompAsset = !string.IsNullOrEmpty(_data.wCompAsset) ? _data.wCompAsset : "";
                            _oldData.wCompName = !string.IsNullOrEmpty(_data.wCompName) ? _data.wCompName : "";
                            _oldData.wCompNationality = !string.IsNullOrEmpty(_data.wCompNationality) ? _data.wCompNationality : "";
                            _oldData.wCompScale = !string.IsNullOrEmpty(_data.wCompScale) ? _data.wCompScale : "";
                            _oldData.wCompType = !string.IsNullOrEmpty(_data.wCompType) ? _data.wCompType : "";
                            _oldData.wCountyCode = !string.IsNullOrEmpty(_data.wCountyCode) ? _data.wCountyCode : "";
                            _oldData.wEstablishment = !string.IsNullOrEmpty(_data.wEstablishment) ? _data.wEstablishment : "";
                            _oldData.wFloor = !string.IsNullOrEmpty(_data.wFloor) ? _data.wFloor : "";
                            _oldData.wHasAssetCert = _data.wHasAssetCert;
                            _oldData.wHouse = !string.IsNullOrEmpty(_data.wHouse) ? _data.wHouse : "";
                            _oldData.wNationality = !string.IsNullOrEmpty(_data.wNationality) ? _data.wNationality : "";
                            _oldData.wPosition = !string.IsNullOrEmpty(_data.wPosition) ? _data.wPosition : "";
                            _oldData.wPostCode = !string.IsNullOrEmpty(_data.wPostCode) ? _data.wPostCode : "";
                            _oldData.wProvinceCode = !string.IsNullOrEmpty(_data.wProvinceCode) ? _data.wProvinceCode : "";
                            _oldData.wStreetCode = !string.IsNullOrEmpty(_data.wStreetCode) ? _data.wStreetCode : "";
                            _oldData.wWorkInfo = !string.IsNullOrEmpty(_data.wWorkInfo) ? _data.wWorkInfo : "";
                            _oldData.RecordState = _data.RecordState;
                            _oldData.wBusinessType = !string.IsNullOrEmpty(_data.wBusinessType) ? _data.wBusinessType : "";
                            _oldData.wBusinessCategory = !string.IsNullOrEmpty(_data.wBusinessCategory) ? _data.wBusinessCategory : "";
                            _oldData.wDialCode = !string.IsNullOrEmpty(_data.wDialCode) ? _data.wDialCode : "";
                            _oldData.wTel = !string.IsNullOrEmpty(_data.wTel) ? _data.wTel : "";
                            //_oldData.wUpdBy = _data.wUpdBy ?? 0;
                            //_oldData.wUpdDt = _data.wUpdDt ?? DateTime.Now;
                        }
                        RaisePropertyChanged("GetEAgentMDCompInfoRst");
                    }
                }
            }
        }

        //if (pFunctionCd == ViewModelCode.POPUPUPLOADFILE.ToString() && pRtnType == PopupResultType.Success) {
        //    Load_AgentMDDoc();
        //}


        public async void SetLinkAgentMD(string pTryRun) {
            var _rp = await _repository.SetLinkEAgentMDAsync(new SetLinkEAgentMDRt {
                AgentCodeIn = __ucAgentVM.wAgentCodeIn,
                IDNo = GetEAgentMDInfoRst.wIDNo,
                TryRun = pTryRun,
                bMainCompNo = LoginInfo.wCompMainNo
            });

            if (pTryRun == "N") {
                if (_rp.msg == "OK") {
                    var _agentCodeIn = __ucAgentVM.wAgentCodeIn;

                    UcAgentVM.wAgentCodeIn = "";

                    UcAgentVM.wAgentCodeIn = _agentCodeIn;

                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                } else {
                    ShowMessage(DialogType.Error, _rp.msg);
                }
            } else {
                if (_rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.msgAgentMDHasReportWithSameIDNo);
                }
            }
        }

        private async void UpdateLoyaltyRatingLst(string pAgentCodeIn) {
            if (!string.IsNullOrEmpty(pAgentCodeIn)) {
                try {
                    List<GetAgentTypeIdentityRtModel> __tmpData = new List<GetAgentTypeIdentityRtModel>();
                    __tmpData.Add(new GetAgentTypeIdentityRtModel() { wAgentCodeIn = pAgentCodeIn });
                    GetAgentTypeIdentityLstRp _rp = await _repository.GetAgentTypeIdentityLstAsync(new GetAgentTypeIdentityLstRt {
                        pData = __tmpData.ToArray()
                    });
                    if (_rp != null) {
                        if (_rp.wLst != null && _rp.wLst.Count() > 0) {
                            AgentTypeIdentityLstResult = new GetAgentTypeIdentityLstResult();
                            AgentTypeIdentityLstResult = _rp.wLst.FirstOrDefault();
                            if (AgentTypeIdentityLstResult.wAgentIdentity.ToLower().Contains("agent")) {
                                LoyaltyRatingLst = Share.Global.OptionLst.LoyaltyRatingOptLst.AgentOptions;
                                ShowLoyaltyRating = Visibility.Visible;
                            } else if (AgentTypeIdentityLstResult.wAgentIdentity.ToLower().Contains("share")) {
                                LoyaltyRatingLst = Share.Global.OptionLst.LoyaltyRatingOptLst.ShareOptions;
                                ShowLoyaltyRating = Visibility.Visible;
                            } else {
                                ShowLoyaltyRating = Visibility.Collapsed;
                            }
                        }
                    }
                } catch (Exception _ex) {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\r\n" + _ex.Message);
                }
            }
        }

        private void AddNewCompInfo() {


            ModelBase _param = new ModelBase() {
                // bData = new List<GetEAgentMDCompInfoResult>(GetEAgentMDCompInfoRst.ToList()),
                bRowID = ParamIn.bRowID,
                bActionType = ActionType.INSERT,
                bFunctionCd = ViewModelCode.POPUPMDAGENTCOMPINFO
            };


            CreatePopup(typeof(PopUpMDAgentCompInfoView), _param.bFunctionCd, _param, false);

        }

        private void EditData(object pRecord) {

            GetEAgentMDCompInfoResult _model = (GetEAgentMDCompInfoResult)pRecord;
            ModelBase _param = new ModelBase() {
                bData = _model,
                bRowID = _model.RowID,
                bActionType = ActionType.UPDATE,
                bFunctionCd = ViewModelCode.POPUPMDAGENTCOMPINFO
            };
            CreatePopup(typeof(PopUpMDAgentCompInfoView), ViewModelCode.POPUPMDAGENTCOMPINFO, _param, false);
        }

        #endregion

    }



}
