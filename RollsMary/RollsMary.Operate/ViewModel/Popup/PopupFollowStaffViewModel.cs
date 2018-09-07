using GalaSoft.MvvmLight.Command;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;

namespace RollsMary.Operate.ViewModel.Popup {
    public class PopupFollowStaffViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        public override void Cleanup() {
            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<PopupFollowStaffViewModel>(TypeKey);
        }

        #region private properties
        private OperateDbRepository __repositoryDb;
        #endregion

        #region Constructor
        public PopupFollowStaffViewModel() {
            __repositoryDb = new OperateDbRepository();
        }
        #endregion

        #region override
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.POPUPFOLLOWSTAFF;
            ModuleTitle = "";
            TitleName = "";

            base.Set_ViewModel();
        }

        public override void Preload() {
            //TranNo = ParamIn.bRefNo;
            LoadLookup();
            LoadFollowUser();
            base.Preload();
        }
        #endregion

        #region properties
        private DateTime _CurDate = DateTime.Now;
        public DateTime CurDate {
            get { return _CurDate; }
            set {
                Set(() => CurDate, ref _CurDate, value);
            }
        }

        private int _CurFollowShiftCode;
        public int CurFollowShiftCode {
            get { return _CurFollowShiftCode; }
            set {
                Set(() => CurFollowShiftCode, ref _CurFollowShiftCode, value);
            }
        }

        private ComboBoxItem _CurLocation;
        public ComboBoxItem CurLocation {
            get { return _CurLocation; }
            set {
                Set(() => CurLocation, ref _CurLocation, value);
                LoadSiteList();
            }
        }

        private mLookupModel _CurSite;
        public mLookupModel CurSite {
            get { return _CurSite; }
            set {
                Set(() => CurSite, ref _CurSite, value);
            }
        }

        private ObservableCollection<mLookupModel> _FollowShiftList;
        public ObservableCollection<mLookupModel> FollowShiftList {
            get {
                return _FollowShiftList;
            }
            set {
                Set(() => FollowShiftList, ref _FollowShiftList, value);
            }
        }

        private ObservableCollection<ComboBoxItem> _LocationList;
        public ObservableCollection<ComboBoxItem> LocationList {
            get {
                return _LocationList;
            }
            set {
                Set(() => LocationList, ref _LocationList, value);
            }
        }

        private ObservableCollection<mLookupModel> _SiteList;
        public ObservableCollection<mLookupModel> SiteList {
            get {
                return _SiteList;
            }
            set {
                Set(() => SiteList, ref _SiteList, value);
            }
        }

        private ObservableCollection<FollowUser> _FollowUserList;
        public ObservableCollection<FollowUser> FollowUserList {
            get {
                return _FollowUserList;
            }
            set {
                Set(() => FollowUserList, ref _FollowUserList, value);
            }
        }

        private ObservableCollection<FollowStaff> _FollowStaffList;
        public ObservableCollection<FollowStaff> FollowStaffList {
            get {
                return _FollowStaffList;
            }
            set {
                Set(() => FollowStaffList, ref _FollowStaffList, value);
            }
        }

        #endregion
        #region Command
        protected RelayCommand<object> _SelectUserCommand;
        public RelayCommand<object> SelectUserCommand {
            get {
                return _SelectUserCommand ??
                       (_SelectUserCommand =
                           new RelayCommand<object>((param) => OnSelectUserCommand(param))
                       );
            }
        }

        protected RelayCommand<object> _CancelCommand;
        public RelayCommand<object> CancelCommand {
            get {
                return _CancelCommand ??
                       (_CancelCommand =
                           new RelayCommand<object>((param) => OnCancelCommand(param))
                       );
            }
        }

        protected RelayCommand<object> _ConfirmCommand;
        public RelayCommand<object> ConfirmCommand {
            get {
                return _ConfirmCommand ??
                       (_ConfirmCommand =
                           new RelayCommand<object>((param) => OnConfirmCommand(param))
                       );
            }
        }

        protected RelayCommand<object> _SerachDataCommand;
        public RelayCommand<object> SerachDataCommand {
            get {
                return _SerachDataCommand ??
                       (_SerachDataCommand =
                           new RelayCommand<object>((param) => OnSerachDataCommand(param))
                       );
            }
        }
        #endregion

        private void OnSelectUserCommand(object param) {
            if (CurFollowShiftCode == 0 || CurLocation == null || CurSite == null) {
                ShowMessage(DialogType.Warning, "請選擇所有信息:  時間、地區、場館");
                return;
            }
            FollowUser fu = (FollowUser)param;
            if (FollowStaffList == null) {
                FollowStaffList = new ObservableCollection<FollowStaff>();
            }
            FollowStaffList.Add(new FollowStaff() {
                RowID = 1,
                wUserCode = fu.wUserCode,
                wCName = fu.wCName,
                wPosition = fu.wPosition,
                wOnDutyTime = CurDate,
                wShift = CurFollowShiftCode,
                wLocationCode = CurLocation.wCode,
                wLocationName = CurLocation.wTitle,
                wSiteCode = CurSite.wCode,
                wSiteName = CurSite.wTitle
            });
        }
        private void OnCancelCommand(object param) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                return;
            }
            FollowStaffList.Remove((FollowStaff)param);
        }
        private void OnConfirmCommand(object param) {
            if (param == null) {

            }
            Run_CloseCommand(PopupResultType.Success);
        }
        private void OnSerachDataCommand(object param) {
            if (param == null) {

            }
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case ViewModelCode.OPERATESETTLE:
                    //OperateSettleSave(pParam.bRt as EOperateSettleProcessRt);
                    break;
            }
        }

        private async void LoadLookup() {
            //測試數據
            FollowShiftList = new ObservableCollection<mLookupModel>() {
                new mLookupModel() { wCode = "1", wTitle="早更" },
                new mLookupModel() { wCode = "2", wTitle="中更" },
                new mLookupModel() { wCode = "3", wTitle="晚更" },
                new mLookupModel() { wCode = "4", wTitle="特更" },
            };

            var _rt = new OP_GetValue_GetOperateLocationGrpLstRt() {
                pTitleField = "",
                pActiveField = 'Y',
                pTypeField = "OPERATELOCATION",
                bPageNumField = 1,
                bPageSizeField = 99999
            };
            var _rp = await __repositoryDb.OP_GetValue_GetOperateLoacationGrpLst(_rt);
            if (_rp.msg == "OK") {
                LocationList = new ObservableCollection<ComboBoxItem>(_rp.wLst.Select(s => new ComboBoxItem() { RowID = s.rowIDField, wCode = s.wCodeField, wTitle = s.wTitleField }).ToList());
            }
        }

        private GetOperateLocationMappingRp Mapping;
        private async void LoadSiteList() {
            if (SiteList != null) {
                SiteList.Clear();
            }
            if (CurLocation != null) {
                if (Mapping == null) {
                    Mapping = __repositoryDb.GetOperateLocationMapping(new GetOperateLocationMappingRt() { pLoacationGrpRid = null });
                }
                if (Mapping.msg == "OK") {
                    var map = Mapping.wLst.Where(w => w.wLocationGrpRid == CurLocation.RowID).Select(s => s.wPlaceCode).ToList();
                    if (map.Count > 0) {
                        var siteLst = SysInfo.mLookup.Where(w => w.wType == "OPERATESITE" && map.Contains(w.wCode)).ToList();
                        SiteList = new ObservableCollection<mLookupModel>(siteLst);
                    }
                } else {
                    ShowMessage(DialogType.Error, Mapping.msg);
                }
            }
        }

        public void LoadFollowUser() {
            //測試數據
            FollowUserList = new ObservableCollection<FollowUser>() {
                new FollowUser(){ wUserCode="1", wCName="陳一文", wPosition="跟單員", wLastOnDutyTime = DateTime.Now, wShift = 1 },
                new FollowUser(){ wUserCode="2", wCName="陳二文", wPosition="跟單員", wLastOnDutyTime = DateTime.Now, wShift = 2 },
                new FollowUser(){ wUserCode="3", wCName="陳三文", wPosition="跟單員", wLastOnDutyTime = DateTime.Now, wShift = 1 },
                new FollowUser(){ wUserCode="4", wCName="陳四文", wPosition="跟單員", wLastOnDutyTime = DateTime.Now, wShift = 3 },
                new FollowUser(){ wUserCode="5", wCName="陳五文", wPosition="跟單員", wLastOnDutyTime = DateTime.Now, wShift = 1 },
            };

        }
    }

    public class FollowUser {
        public string wUserCode { get; set; }
        public string wCName { get; set; }
        public string wPosition { get; set; }
        public DateTime wLastOnDutyTime { get; set; }
        public int wShift { get; set; }
    }

    public class FollowStaff {
        public int RowID { get; set; }
        public string wUserCode { get; set; }
        public string wCName { get; set; }
        public string wPosition { get; set; }
        public DateTime wOnDutyTime { get; set; }
        public int wShift { get; set; }
        public string wLocationCode { get; set; }
        public string wLocationName { get; set; }
        public string wSiteCode { get; set; }
        public string wSiteName { get; set; }
    }

    public class ComboBoxItem {
        public long RowID { get; set; }
        public string wCode { get; set; }
        public string wTitle { get; set; }
    }
}
