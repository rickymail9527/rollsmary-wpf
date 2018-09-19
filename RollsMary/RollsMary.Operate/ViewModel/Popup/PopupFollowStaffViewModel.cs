using GalaSoft.MvvmLight.Command;
using RollsMary.Operate.OperateDbService;
using RollsMary.Operate.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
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
                LoadFollowShift();
            }
        }

        private GetOpFollowShiftLstResult _CurFollowShift;
        public GetOpFollowShiftLstResult CurFollowShift {
            get { return _CurFollowShift; }
            set {
                Set(() => CurFollowShift, ref _CurFollowShift, value);
            }
        }

        private Option _CurLocation;
        public Option CurLocation {
            get { return _CurLocation; }
            set {
                Set(() => CurLocation, ref _CurLocation, value);
                LoadSiteList();
                LoadFollowShift();
            }
        }

        private mLookupModel _CurSite;
        public mLookupModel CurSite {
            get { return _CurSite; }
            set {
                Set(() => CurSite, ref _CurSite, value);
                LoadFollowShift();
            }
        }

        private string _SerachText;
        public string SerachText {
            get { return _SerachText; }
            set {
                Set(() => SerachText, ref _SerachText, value);
            }
        }

        private ObservableCollection<Option> _LocationList;
        public ObservableCollection<Option> LocationList {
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

        private ObservableCollection<GetOpFollowShiftLstResult> _FollowShiftLstResult;

        public ObservableCollection<GetOpFollowShiftLstResult> FollowShiftLstResult {
            get { return _FollowShiftLstResult; }
            set { Set(() => FollowShiftLstResult, ref _FollowShiftLstResult, value); }
        }

        private ObservableCollection<OP_GetUsrListForOperateResult> _FollowUserList;
        public ObservableCollection<OP_GetUsrListForOperateResult> FollowUserList {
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
        public override bool Before_SaveCommand() {
            if (FollowStaffList == null || FollowStaffList.Count == 0) {
                ShowMessage(DialogType.Warning, Lang.msgNoDataFollowStaff);
                return false;
            }
            return base.Before_SaveCommand();
        }
        public override void Run_SaveCommand() {
            SaveData();
            base.Run_SaveCommand();
        }

        public override void Run_SearchCommand() {

            base.Run_SearchCommand();
        }
        #endregion

        private void OnSelectUserCommand(object param) {
            if (CurFollowShift == null || CurLocation == null || CurSite == null) {
                ShowMessage(DialogType.Warning, Lang.msgChooseShirtLoactionSite);
                return;
            }
            OP_GetUsrListForOperateResult fu = (OP_GetUsrListForOperateResult)param;
            if (FollowStaffList == null) {
                FollowStaffList = new ObservableCollection<FollowStaff>();
            } else {
                if (FollowStaffList.Where(w => w.wFollowBy == fu.rowIDField && w.wShift == CurFollowShift.wShift).Count() > 0) {
                    ShowMessage(DialogType.Warning, Lang.msgFollowStaffExits);
                    return;
                }
            }
            FollowStaffList.Add(new FollowStaff() {
                wDate = CurDate,
                wFollowByCName = fu.wCNameField,
                wTitle = fu.wTitleField,
                wDutyLocation = CurLocation.Key,
                wDutyLocationName = CurLocation.Title,
                wDutySiteName = CurSite.wTitle,
                wDutySiteCode = CurSite.wCode,
                wFollowBy = fu.rowIDField,
                wShift = CurFollowShift.wShift,
                wStartDateTime = CurFollowShift.wStartDateTime,
                wEndDateTime = CurFollowShift.wEndDateTime,
                wStatus = "I",
            });
        }
        private void OnCancelCommand(object param) {
            if (MessageBox.Show(Lang.global_MsgAskConfirmDel, Lang.global_txtAskConfirm, MessageBoxButton.OKCancel) != MessageBoxResult.OK) {
                return;
            }
            FollowStaffList.Remove((FollowStaff)param);
        }
        private void OnConfirmCommand(object param) {
            //Check_ActionCodeProcess("SAVE", new ModelBase() { bRowID = 0, bData = "" });
            Run_Base_Command(CommandLst.SaveCommand);
        }

        private void SaveData() {
            var lst = new List<OpFollowStaff>();
            foreach (var item in FollowStaffList) {
                lst.Add(new OpFollowStaff() {
                    RecordState = 'I',
                    RowID = 0,
                    wDate = item.wDate,
                    wDutyLocation = item.wDutyLocation,
                    wDutySiteCode = item.wDutySiteCode,
                    wFollowBy = item.wFollowBy,
                    wShift = item.wShift,
                    wStartDateTime = item.wStartDateTime,
                    wEndDateTime = item.wEndDateTime,
                    wStatus = "I",
                    wUpdDt = DateTime.UtcNow.AddHours(8),
                    wUpdBy = base.UpdateUserRid ?? 0
                });
            }
            var _rt = new SetProcessOpFollowStaffRt();
            _rt.pOpFollowStaffLst = lst.ToArray();
            _rt.pReturnResultSet = 'N';
            try {
                var _rp = __repositoryDb.SetProcessOpFollowStaff(_rt);
                if (_rp.msg == "OK") {
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                    Run_CloseCommand(PopupResultType.Success);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + "\n" + _rp.msg);
                }
            } catch (Exception) {

                throw;
            }
        }
        private void OnSerachDataCommand(object param) {
            LoadFollowUser();
        }

        public override void px_ProcessAction(string pFunctionCd, string pActionType, ModelBase pParam) {
            switch (pFunctionCd) {
                case ViewModelCode.OPERATESETTLE:
                    //OperateSettleSave(pParam.bRt as EOperateSettleProcessRt);
                    break;
            }
        }

        private async void LoadLookup() {
            var _rt = new OP_GetValue_GetOperateLocationGrpLstRt() {
                pTitleField = "",
                pActiveField = 'Y',
                pTypeField = "OPERATELOCATION",
                bPageNumField = 1,
                bPageSizeField = 99999
            };
            var _rp = await __repositoryDb.OP_GetValue_GetOperateLoacationGrpLst(_rt);
            if (_rp.msg == "OK") {
                LocationList = new ObservableCollection<Option>(_rp.wLst.Select(s => new Option() { KeyID = s.rowIDField, Key = s.wCodeField, Title = s.wTitleField }).ToList());
            }
        }

        private GetOperateLocationMappingRp Mapping;
        private void LoadSiteList() {
            if (SiteList != null) {
                SiteList.Clear();
            }
            if (CurLocation != null) {
                if (Mapping == null) {
                    Mapping = __repositoryDb.GetOperateLocationMapping(new GetOperateLocationMappingRt() { pLoacationGrpRid = null });
                }
                if (Mapping.msg == "OK") {
                    var map = Mapping.wLst.Where(w => w.wLocationGrpRid == CurLocation.KeyID).Select(s => s.wPlaceCode).ToList();
                    if (map.Count > 0) {
                        var siteLst = SysInfo.mLookup.Where(w => w.wType == "OPERATESITE" && map.Contains(w.wCode)).ToList();
                        SiteList = new ObservableCollection<mLookupModel>(siteLst);
                    }
                } else {
                    ShowMessage(DialogType.Error, Mapping.msg);
                }
            }
        }

        private async void LoadFollowShift() {
            if (FollowShiftLstResult != null) {
                FollowShiftLstResult.Clear();
            }
            if (CurLocation == null || CurSite == null) {
                return;
            }
            GetOpFollowShiftLstRt _rt = new GetOpFollowShiftLstRt() { };
            _rt.pDate = CurDate;
            _rt.pDutyLocation = CurLocation.Key;
            _rt.pDutySiteCode = CurSite.wCode;
            _rt.pShift = null;
            _rt.bPageNum = 1;
            _rt.bPageSize = 999;
            GetOpFollowShiftLstRp _c = await __repositoryDb.GetOpFollowShiftLst(_rt);
            if (_c.msg == "OK") {
                if (_c.wRecordCount > 0) {
                    FollowShiftLstResult = new ObservableCollection<GetOpFollowShiftLstResult>(_c.wLst);
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _c.msg);
            }
        }

        public async void LoadFollowUser() {
            try {
                IsBusy = true;
                if (FollowUserList != null) {
                    FollowUserList.Clear();
                }
                GetUsrListForOperateRt _rt = new GetUsrListForOperateRt();
                _rt.pSerachText = SerachText;
                var _rp = await __repositoryDb.GetUsrListForOperate(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {
                        FollowUserList = new ObservableCollection<OP_GetUsrListForOperateResult>(_rp.wLst);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } finally {
                IsBusy = false;
            }

        }
    }

    public class FollowStaff {
        public long? wFollowBy { get; set; }
        public string wFollowByCName { get; set; }
        public string wTitle { get; set; }
        public DateTime? wDate { get; set; }
        public int? wShift { get; set; }
        public DateTime? wStartDateTime { get; set; }
        public DateTime? wEndDateTime { get; set; }
        public string wStatus { get; set; }
        public string wDutyLocation { get; set; }
        public string wDutyLocationName { get; set; }
        public string wDutySiteCode { get; set; }
        public string wDutySiteName { get; set; }
    }

    public class ComboBoxItem {
        public long RowID { get; set; }
        public string wCode { get; set; }
        public string wTitle { get; set; }
    }
}
