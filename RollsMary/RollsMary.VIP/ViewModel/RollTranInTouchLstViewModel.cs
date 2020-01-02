using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.VIP.Model.Extend;
using RollsMary.VIP.Service;
using RollsMary.VIP.View;
using RollsMary.VIP.VIPService;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.VIP.ViewModel {

    public class RollTranInTouchLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            UcAgentVM.Cleanup();
            UcDateTimePeriodVM.Cleanup();

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RollTranInTouchLstViewModel>(TypeKey);
            //  GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }



        #region "private properties"
        private IVIPRepository __repository;

        public RelayCommand ShowFilterCommand { get; private set; }

        #endregion "private properties"

        public RollTranInTouchLstViewModel(IVIPRepository pRepository) {
            __repository = pRepository;
            ShowFilterCommand = new RelayCommand(ShowFilter);
        }





        private bool __IsShowFilter = true;
        public bool IsShowFilter {
            get { return __IsShowFilter; }
            set {
                Set(() => IsShowFilter, ref __IsShowFilter, value);
            }
        }

        //private SortingList __SortingLst;
        //public SortingList SortingLst {
        //    get { return __SortingLst; }
        //    set {
        //        Set(() => SortingLst, ref __SortingLst, value);
        //    }
        //}


        //private UcDateViewModel _UcDateVM;

        //public UcDateViewModel UcDateVM {
        //    get {
        //        if (_UcDateVM == null) {
        //            _UcDateVM = new UcDateViewModel();
        //            _UcDateVM.IsShowDate = true;
        //            // _UcDateVM.wDate = LoginInfo.wPlaceDate;
        //            _UcDateVM.wDate = DateTime.Now.Date;
        //            //_UcAgentVM.vis
        //            //_UcDateVM.wDateText = Lang.wInDateTime + " : ";
        //            _UcDateVM.IsShowDateText = false;
        //            // _UcDateVM.DatePickerDisplayDateStart = DateTime.Now;
        //        }
        //        return _UcDateVM;
        //    }
        //    set {
        //        Set(() => UcDateVM, ref _UcDateVM, value);
        //    }
        //}

        private UcDateTimePeriodViewModel _UcDateTimePeriodVM;
        public UcDateTimePeriodViewModel UcDateTimePeriodVM {
            get {
                if (_UcDateTimePeriodVM == null) {

                    _UcDateTimePeriodVM = new UcDateTimePeriodViewModel();
                    _UcDateTimePeriodVM.IsShowTime = false;
                    _UcDateTimePeriodVM.IsShowDateShift = false;
                    //UcDateTimePeriodVM.wFmDate = UcDateTimePeriodVM.wToDate = null;
                    UcDateTimePeriodVM.wFmDate = UcDateTimePeriodVM.wToDate = DateTime.Now;
                    UcDateTimePeriodVM.VisTxtDate = Visibility.Collapsed;
                    UcDateTimePeriodVM.txtDate = Lang.txtDateOption + ":";



                }

                return _UcDateTimePeriodVM;
            }
            set { Set(() => UcDateTimePeriodVM, ref _UcDateTimePeriodVM, value); }
        }


        //private List<Option> _TeamFollowStaff = new List<Option>();
        //public List<Option> TeamFollowStaff {
        //    get {
        //        return _TeamFollowStaff;
        //    }
        //    set { Set(() => TeamFollowStaff, ref _TeamFollowStaff, value); }
        //}

        //private bool _IsShowAllLog = false;
        //public bool IsShowAllLog {
        //    get {
        //        return _IsShowAllLog;
        //    }
        //    set { Set(() => IsShowAllLog, ref _IsShowAllLog, value); }
        //}



        //private long? _wStaffId;
        //public long? wStaffId { get { return _wStaffId; } set { Set(() => wStaffId, ref _wStaffId, value); } }

        private string _wCompanyValue = "0";
        public string wCompanyValue { get { return _wCompanyValue; } set { Set(() => wCompanyValue, ref _wCompanyValue, value); } }


        private string _wSelectedInTouchStatus = "";
        public string wSelectedInTouchStatus { get { return _wSelectedInTouchStatus; } set { Set(() => wSelectedInTouchStatus, ref _wSelectedInTouchStatus, value); } }

        private UcAgentViewModel _UcAgentVM;
        public UcAgentViewModel UcAgentVM {
            get {
                //Load when using control
                if (_UcAgentVM == null) {
                    _UcAgentVM = new UcAgentViewModel(this.FunctionCd);
                    _UcAgentVM.VisAgentCodeText = Visibility.Collapsed;
                    //_UcAgentCodeVM.PropertyChanged += _UcAgentCodeVM_PropertyChanged;
                }
                return _UcAgentVM;
            }
            set {
                Set(() => UcAgentVM, ref _UcAgentVM, value);
            }

        }

        private List<RegionInTouchModel> __RegionInTouchLst;
        public List<RegionInTouchModel> RegionInTouchLst {
            get { return __RegionInTouchLst; }
            set {
                Set(() => RegionInTouchLst, ref __RegionInTouchLst, value);
                RaisePropertyChanged("RegionInTouchLst");
            }
        }

        private List<GetRollTranInTouchLstResult> _GetRollTranInTouchLst;
        public List<GetRollTranInTouchLstResult> GetRollTranInTouchLst {
            get { return _GetRollTranInTouchLst; }
            set { Set(() => GetRollTranInTouchLst, ref _GetRollTranInTouchLst, value); }
        }

        private List<GetRollTranInTouchLst_HistoryResult> _RollTranInTouchLst_History;
        public List<GetRollTranInTouchLst_HistoryResult> RollTranInTouchLst_History {
            get { return _RollTranInTouchLst_History; }
            set { Set(() => RollTranInTouchLst_History, ref _RollTranInTouchLst_History, value); }
        }

        private RollTranInTouchSortingLst _RollTranSortingLst;
        public RollTranInTouchSortingLst RollTranSortingLst {
            get { return _RollTranSortingLst; }
            set { Set(() => RollTranSortingLst, ref _RollTranSortingLst, value); }
        }


        private RelayCommand<object> __ShowLogCommand;
        public RelayCommand<object> ShowLogCommand {
            get {
                if (__ShowLogCommand == null) {
                    __ShowLogCommand = new RelayCommand<object>((param) => OnShowLog(param));
                }
                return __ShowLogCommand;
            }
        }

        private RelayCommand<object> __ShowRegionCommand;
        public RelayCommand<object> ShowRegionCommand {
            get {
                if (__ShowRegionCommand == null) {
                    __ShowRegionCommand = new RelayCommand<object>((param) => OnShowRegion(param));
                }
                return __ShowRegionCommand;
            }
        }

        //private RelayCommand<object> __ShowAllLogCommand;
        //public RelayCommand<object> ShowAllLogCommand {
        //    get {
        //        if (__ShowAllLogCommand == null) {
        //            //  __ShowAllLogCommand = new RelayCommand<object>((param) => OnShowAllLog(param));
        //        }
        //        return __ShowAllLogCommand;
        //    }
        //}

        private RelayCommand<string> __Base_PopPageCommand;
        public RelayCommand<string> Base_PopPageCommand {
            get {
                if (__Base_PopPageCommand == null) {
                    __Base_PopPageCommand = new RelayCommand<string>((param) => CreatePopup_AgentSummary(param));
                }
                return __Base_PopPageCommand;
            }
        }

        private RelayCommand __exportCommand;
        public RelayCommand ExportCommand {
            get {
                if (__exportCommand == null)
                    __exportCommand = new RelayCommand(OnExportCommand);
                return __exportCommand;
            }
        }

        private RelayCommand<object> __SortingCommand;

        public RelayCommand<object> SortingCommand {
            get {
                if (__SortingCommand == null) {
                    __SortingCommand = new RelayCommand<object>((param) => OnSortingCommand(param));
                }
                return __SortingCommand;
            }
        }



        #region "public function"
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.ROLLTRANINTOUCHLST;
            ModuleTitle = Lang.typeROLLTRANINTOUCHLST_Core;
            TitleName = Lang.typeROLLTRANINTOUCHLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            // Run_Base_Command(CommandLst.SearchCommand);
            //  LoadData(true);
            InitControl();
            base.Preload();
        }


        public override void Run_AddCommand() {
            OnAddInTouch();
            base.Run_AddCommand();
        }


        public override void Run_SearchCommand() {
            LoadData(true);
            base.Run_SearchCommand();
        }

        public override void Run_ExportCommand() {
            OnExportCommand();
            base.Run_ExportCommand();
        }


        private ICommand _EditServiceCommand;

        public ICommand EditServiceCommand {
            get {
                if (_EditServiceCommand == null) {
                    _EditServiceCommand = new RelayCommand<object>((param) => OnEditInTouch(param));
                }
                return _EditServiceCommand;
            }
        }

        private ICommand _AddServiceCommand;

        public ICommand AddServiceCommand {
            get {
                if (_AddServiceCommand == null) {
                    _AddServiceCommand = new RelayCommand<object>((param) => OnAddInTouch_Record(param));
                }
                return _AddServiceCommand;
            }
        }

        private ICommand _AddServiceFromRegionCommand;

        public ICommand AddServiceFromRegionCommand {
            get {
                if (_AddServiceFromRegionCommand == null) {
                    _AddServiceFromRegionCommand = new RelayCommand<object>((param) => OnAddInTouch());
                }
                return _AddServiceFromRegionCommand;
            }
        }



        private ICommand _SearchCommand;

        public ICommand SearchCommand {
            get {
                if (_SearchCommand == null) {
                    _SearchCommand = new RelayCommand(Run_SearchCommand);
                }
                return _SearchCommand;
            }
        }




        //private ICommand _DelCommand;

        //public ICommand DelCommand {
        //    get {
        //        if (_DelCommand == null) {
        //            _DelCommand = new RelayCommand<GetVIPServiceListResult>((param) => OnDeleteService(param));
        //        }
        //        return _DelCommand;
        //    }
        //}



        public override void Run_ResetCommand() {
            // Cleanup();
            UcAgentVM = null;
            //UcDateVM = null;
            UcDateTimePeriodVM = null;
            wSelectedInTouchStatus = "";
            wCompanyValue = "0";

            base.Run_ResetCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success) {
                Run_Base_Command(CommandLst.SearchCommand);
            }
        }



        public void ShowFilter() {

            IsShowFilter = !IsShowFilter;
        }

        #endregion

        #region "private function"
        private void InitControl() {
            //foreach (var item in UcTeamMemberVM.AllTeamMemberResult.Where(x => x.wDept == "HOUSEKEEPER").Select(i => new { i.wUsrRID, i.wCName }).Distinct()) {
            //    TeamFollowStaff.Add(new Option {
            //        KeyID = item.wUsrRID ?? 0,
            //        Title = item.wCName
            //    });
            //}

            //UcTeamMemberVM.SelectedDepartment = UcTeamMemberVM.DepartmentResult.Where(x => x.Key == "HOUSEKEEPER").FirstOrDefault();
            //UcTeamMemberVM.IsShowTeamMember = true;
            //UcTeamMemberVM.IsShowDepartment = false;
            //UcTeamMemberVM.IsShowTeam = false;
            //UcTeamMemberVM.IsShowAllDepartment = false;
            //UcTeamMemberVM.IsShowDepartmentLabel = false;
            //UcTeamMemberVM.IsShowTeamLabel = false;
            //UcTeamMemberVM.IsShowTeamMemberLabel = false;

            RollTranSortingLst = new RollTranInTouchSortingLst();
        }

        private async void LoadData(bool isSearch = false) {

            try {
                IsBusy = true;

                GetRollTranInTouchLstRt _rt = new GetRollTranInTouchLstRt();

                if (isSearch) {
                    _rt = new GetRollTranInTouchLstRt() {
                        pCompNo = int.Parse(wCompanyValue),
                        pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        pFromDate = UcDateTimePeriodVM.wFmDate,
                        pToDate = UcDateTimePeriodVM.wToDate,
                        pStatus = string.IsNullOrEmpty(wSelectedInTouchStatus) ? null : wSelectedInTouchStatus
                    };
                } else {
                    _rt = new GetRollTranInTouchLstRt() {
                        pCompNo = 0,
                        pAgentCodeIn = null,
                        pFromDate = DateTime.Today,
                        pToDate = DateTime.Today,
                        pStatus = null
                    };
                }


                GetRollTranInTouchLstRp _rp = await __repository.GetRollTranInTouchLstAsync(_rt);


                GetRollTranInTouchLst_HistoryRt _rt_History = new GetRollTranInTouchLst_HistoryRt() {
                    pRollTranNo = null
                };
                GetRollTranInTouchLst_HistoryRp _rp_History = await __repository.GetRollTranInTouchLst_HistoryAsync(_rt_History);

                RegionInTouchLst = new List<RegionInTouchModel>();


                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {


                        GetRollTranInTouchLst = _rp.wLst.ToList();
                        RollTranInTouchLst_History = _rp_History.wLst.ToList();

                        foreach (GetRollTranInTouchLstResult rollTranInTouch in GetRollTranInTouchLst) {
                            rollTranInTouch.wRollTranInTouchHistory = RollTranInTouchLst_History.Where(a => a.wRollTranNo == rollTranInTouch.wTranNo).ToArray();

                        }

                        //init RegionLst
                        //foreach (UcCompanyModel company in SysInfo.UcCompany.GroupBy(a => a.wLocation).Select(group => group.First())) {
                        //    RegionInTouchModel regionInTouch = new RegionInTouchModel();
                        //    regionInTouch.wCode = company.wLocation;
                        //    regionInTouch.wTitle = "";
                        //    //regionInTouch.wSeqNo = company.wSeqNo;

                        //    RegionInTouchLst.Add(regionInTouch);
                        //}

                        foreach (GetRollTranInTouchLstResult region in GetRollTranInTouchLst.GroupBy(a => a.wLocationCode).Select(group => group.First())) {
                            RegionInTouchModel regionInTouch = new RegionInTouchModel();
                            regionInTouch.wCode = region.wLocationCode;
                            regionInTouch.wTitle = region.wLocationTitle;
                            RegionInTouchLst.Add(regionInTouch);
                        }


                        foreach (RegionInTouchModel regionInTouch in RegionInTouchLst) {
                            regionInTouch.GetRollTranInTouchLst = GetRollTranInTouchLst.Where(a => a.wLocationCode == regionInTouch.wCode).ToList();
                            regionInTouch.IsShowDetail = regionInTouch.GetRollTranInTouchLst.Count() > 0 ? true : false;
                            //regionInTouch.wTitle = GetRollTranInTouchLst.Where(a => a.wLocationCode == regionInTouch.wCode).Select(a => a.wLocationTitle).FirstOrDefault();
                        }



                    } else {
                        //GetVIPServiceList = new List<GetVIPServiceListResult>();
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }

        }

        private void OnExportCommand() {
            String strExtend = string.Format("pReport={0}&pCompNo={1}&pAgentCodeIn={2}&pFromDate={3}&pToDate={4}&pStatus={5}",
                                             "ROLLTRANINTOUCHRPT",
                                             wCompanyValue,
                                             UcAgentVM.wAgentCodeIn,
                                             Utils.DateTimeToString(UcDateTimePeriodVM.wFmDate == LoginInfo.wPlaceDate ? DateTime.MinValue : UcDateTimePeriodVM.wFmDate, ConstantString.STR_DATE),
                                             Utils.DateTimeToString(UcDateTimePeriodVM.wToDate == LoginInfo.wPlaceDate ? DateTime.MinValue : UcDateTimePeriodVM.wToDate, ConstantString.STR_DATE),
                                             string.IsNullOrEmpty(wSelectedInTouchStatus) ? null : wSelectedInTouchStatus
                                             );

            Call_ExcelExport(strExtend, base.FunctionCd);
        }

        private async void Call_ExcelExport(string pParam, string pFunctionCd = null, int filterRowNumber = 0) {
            IsBusy = true;
            try {
                GenAccessTokenRp _rp = await __repository.GenAccessToken(pParam);
                if (_rp == null) return;
                if (_rp.msg == ConstantString.STR_OK) {
                    GetExcelExportRp _grp = await __repository.GetExcelExport(_rp.bToken);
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

        private void OnShowLog(object pData) {
            ((GetRollTranInTouchLstResult)pData).IsShowHistory = ((GetRollTranInTouchLstResult)pData).IsShowHistory != true ? true : false;
        }

        private void OnShowRegion(object pData) {
            ((RegionInTouchModel)pData).IsShowDetail = ((RegionInTouchModel)pData).IsShowDetail != true ? true : false;
            RaisePropertyChanged("RegionInTouchLst");
        }


        private void OnSortingCommand(object pSortObj) {

            string _OrderByStr = (pSortObj as object[])[0].ToString();

            RegionInTouchModel RegionLst = (pSortObj as object[])[1] as RegionInTouchModel;

            List<GetRollTranInTouchLstResult> GetRollTranInTouchLst = RegionLst.GetRollTranInTouchLst;

            IsBusy = true;

            ClearSorting(_OrderByStr, RollTranSortingLst);

            switch (_OrderByStr) {
                case "wLocationTitle":
                    RollTranSortingLst.wLocationTitle = !RollTranSortingLst.wLocationTitle;
                    if (RollTranSortingLst.wLocationTitle) {
                        GetRollTranInTouchLst = GetRollTranInTouchLst.OrderByDescending(x => x.wLocationTitle).ToList();
                    } else {
                        GetRollTranInTouchLst = GetRollTranInTouchLst.OrderBy(x => x.wLocationTitle).ToList();
                    }
                    break;

                case "wCompCName":
                    RollTranSortingLst.wCompCName = !RollTranSortingLst.wCompCName;
                    if (RollTranSortingLst.wCompCName) {
                        GetRollTranInTouchLst = GetRollTranInTouchLst.OrderByDescending(x => x.wCompCName).ToList();
                    } else {
                        GetRollTranInTouchLst = GetRollTranInTouchLst.OrderBy(x => x.wCompCName).ToList();
                    }
                    break;

                case "wAgentCode_Display":
                    RollTranSortingLst.wAgentCode_Display = !RollTranSortingLst.wAgentCode_Display;
                    if (RollTranSortingLst.wAgentCode_Display) {
                        GetRollTranInTouchLst = GetRollTranInTouchLst.OrderByDescending(x => x.wAgentCode_Display).ToList();
                    } else {
                        GetRollTranInTouchLst = GetRollTranInTouchLst.OrderBy(x => x.wAgentCode_Display).ToList();
                    }
                    break;

                case "wAgentCName":
                    RollTranSortingLst.wAgentCName = !RollTranSortingLst.wAgentCName;
                    if (RollTranSortingLst.wAgentCName) {
                        GetRollTranInTouchLst = GetRollTranInTouchLst.OrderByDescending(x => x.wAgentCName).ToList();
                    } else {
                        GetRollTranInTouchLst = GetRollTranInTouchLst.OrderBy(x => x.wAgentCName).ToList();
                    }
                    break;

                case "wAgentIdentityType":
                    RollTranSortingLst.wAgentIdentityType = !RollTranSortingLst.wAgentIdentityType;
                    if (RollTranSortingLst.wAgentIdentityType) {
                        GetRollTranInTouchLst = GetRollTranInTouchLst.OrderByDescending(x => x.wAgentIdentityType).ToList();
                    } else {
                        GetRollTranInTouchLst = GetRollTranInTouchLst.OrderBy(x => x.wAgentIdentityType).ToList();
                    }
                    break;

                case "wProduct":
                    RollTranSortingLst.wProduct = !RollTranSortingLst.wProduct;
                    if (RollTranSortingLst.wProduct) {
                        GetRollTranInTouchLst = GetRollTranInTouchLst.OrderByDescending(x => x.wProduct).ToList();
                    } else {
                        GetRollTranInTouchLst = GetRollTranInTouchLst.OrderBy(x => x.wProduct).ToList();
                    }
                    break;

                case "wCurrCode":
                    RollTranSortingLst.wCurrCode = !RollTranSortingLst.wCurrCode;
                    if (RollTranSortingLst.wCurrCode) {
                        GetRollTranInTouchLst = GetRollTranInTouchLst.OrderByDescending(x => x.wCurrCode).ToList();
                    } else {
                        GetRollTranInTouchLst = GetRollTranInTouchLst.OrderBy(x => x.wCurrCode).ToList();
                    }
                    break;

                case "wRollingKey":
                    RollTranSortingLst.wRollingKey = !RollTranSortingLst.wRollingKey;
                    if (RollTranSortingLst.wRollingKey) {
                        GetRollTranInTouchLst = GetRollTranInTouchLst.OrderByDescending(x => x.wRollingKey).ToList();
                    } else {
                        GetRollTranInTouchLst = GetRollTranInTouchLst.OrderBy(x => x.wRollingKey).ToList();
                    }
                    break;

                case "wWinLoss":
                    RollTranSortingLst.wWinLoss = !RollTranSortingLst.wWinLoss;
                    if (RollTranSortingLst.wWinLoss) {
                        GetRollTranInTouchLst = GetRollTranInTouchLst.OrderByDescending(x => x.wWinLoss).ToList();
                    } else {
                        GetRollTranInTouchLst = GetRollTranInTouchLst.OrderBy(x => x.wWinLoss).ToList();
                    }
                    break;

                case "wInDateTime":
                    RollTranSortingLst.wInDateTime = !RollTranSortingLst.wInDateTime;
                    if (RollTranSortingLst.wInDateTime) {
                        GetRollTranInTouchLst = GetRollTranInTouchLst.OrderByDescending(x => x.wInDateTime).ToList();
                    } else {
                        GetRollTranInTouchLst = GetRollTranInTouchLst.OrderBy(x => x.wInDateTime).ToList();
                    }
                    break;

                case "wInTouchStatus":
                    RollTranSortingLst.wInTouchStatus = !RollTranSortingLst.wInTouchStatus;
                    if (RollTranSortingLst.wInTouchStatus) {
                        GetRollTranInTouchLst = GetRollTranInTouchLst.OrderByDescending(x => x.wInTouchStatus).ToList();
                    } else {
                        GetRollTranInTouchLst = GetRollTranInTouchLst.OrderBy(x => x.wInTouchStatus).ToList();
                    }
                    break;
            }
            foreach (RegionInTouchModel intouch in RegionInTouchLst) {
                if (intouch.wCode == RegionLst.wCode)
                    intouch.GetRollTranInTouchLst = GetRollTranInTouchLst;
            }

            RaisePropertyChanged("RegionInTouchLst");
            IsBusy = false;
        }

        private void ClearSorting(string pOrderStr, RollTranInTouchSortingLst pSortList) {
            if (pOrderStr != "wTitle") pSortList.wLocationTitle = true;
            if (pOrderStr != "wCompCName") pSortList.wCompCName = true;
            if (pOrderStr != "wAgentCode_Display") pSortList.wAgentCode_Display = true;
            if (pOrderStr != "wAgentCName") pSortList.wAgentCName = true;
            if (pOrderStr != "wAgentIdentityType") pSortList.wAgentIdentityType = true;
            if (pOrderStr != "wProduct") pSortList.wProduct = true;
            if (pOrderStr != "wCurrCode") pSortList.wCurrCode = true;
            if (pOrderStr != "wRollingKey") pSortList.wRollingKey = true;
            if (pOrderStr != "wWinLoss") pSortList.wWinLoss = true;
            if (pOrderStr != "wInDateTime") pSortList.wInDateTime = true;
            if (pOrderStr != "wInTouchStatus") pSortList.wInTouchStatus = true;
        }

        private void OnEditInTouch(object param) {
            //Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = param, bActionType = _at, bPageActionType = _at }, ViewModelCode.ROLLTRANINTOUCHDTL);

            //CreatePopup(typeof(RollTranInTouchDtlView).Module.Name, typeof(RollTranInTouchDtlView).FullName, FunctionCd, new ModelBase() {
            //    bActionType = ActionType.UPDATE,
            //    bData = param
            //}, true, ActionType.UPDATE);

            GetRollTranInTouchLst_HistoryResult data = param as GetRollTranInTouchLst_HistoryResult;

            ActionType _at = ActionType.UPDATE;
            ModelBase _ModelBaseData = new ModelBase() {
                bActionType = ActionType.UPDATE,
                bAgentCodeIn = data.wAgentCodeIn,
                bData = param
            };

            CreatePopupCustom(typeof(RollTranInTouchDtlView), TypeKey, _ModelBaseData, true, _at, true, false, false, ScrollBarVisibility.Disabled, Lang.txtEditInTouchInfo);

        }

        private void OnAddInTouch_Record(object param) {
            //ActionType _at = ActionType.INSERT;
            //Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bActionType = _at, bPageActionType = _at }, ViewModelCode.ROLLTRANINTOUCHDTL);
            GetRollTranInTouchLstResult data = param as GetRollTranInTouchLstResult;

            //CreatePopup(typeof(RollTranInTouchDtlView).Module.Name, typeof(RollTranInTouchDtlView).FullName, FunctionCd, new ModelBase() {
            //    bActionType = ActionType.INSERT,
            //    bAgentCodeIn = data.wAgentCodeIn,
            //    bData = param
            //}, true, ActionType.INSERT);


            ActionType _at = ActionType.INSERT;
            ModelBase _ModelBaseData = new ModelBase() {
                bActionType = ActionType.INSERT,
                bAgentCodeIn = data.wAgentCodeIn,
                bData = param
            };

            CreatePopupCustom(typeof(RollTranInTouchDtlView), TypeKey, _ModelBaseData, true, _at, true, false, false, ScrollBarVisibility.Disabled, Lang.txtAddInTouchInfo);


        }

        private void OnAddInTouch() {
            //CreatePopup(typeof(RollTranInTouchDtlView).Module.Name, typeof(RollTranInTouchDtlView).FullName, FunctionCd, new ModelBase() {
            //    bActionType = ActionType.INSERT,
            //    bAgentCodeIn = string.Empty
            //}, true, ActionType.INSERT);

            ActionType _at = ActionType.INSERT;
            ModelBase _ModelBaseData = new ModelBase() {
                bActionType = ActionType.INSERT,
                bAgentCodeIn = string.Empty
            };

            CreatePopupCustom(typeof(RollTranInTouchDtlView), TypeKey, _ModelBaseData, true, _at, true, false, false, ScrollBarVisibility.Disabled, Lang.txtAddInTouchInfo);



        }



        #endregion


    }

    public class RollTranInTouchSortingLst : INotifyPropertyChanged {
        private bool _wLocationTitle = true;
        public bool wLocationTitle {
            get { return _wLocationTitle; }
            set {
                _wLocationTitle = value;
                OnPropertyChanged("wLocationTitle");
            }
        }

        private bool _wCompCName = true;
        public bool wCompCName {
            get { return _wCompCName; }
            set {
                _wCompCName = value;
                OnPropertyChanged("wCompCName");
            }
        }

        private bool _wAgentCode_Display = true;
        public bool wAgentCode_Display {
            get { return _wAgentCode_Display; }
            set {
                _wAgentCode_Display = value;
                OnPropertyChanged("wAgentCode_Display");
            }
        }

        private bool _wAgentCName = true;
        public bool wAgentCName {
            get { return _wAgentCName; }
            set {
                _wAgentCName = value;
                OnPropertyChanged("wAgentCName");
            }
        }

        private bool _wAgentIdentityTitle = true;
        public bool wAgentIdentityType {
            get { return _wAgentCName; }
            set {
                _wAgentIdentityTitle = value;
                OnPropertyChanged("wAgentIdentityType");
            }
        }

        private bool _wProduct = true;
        public bool wProduct {
            get { return _wProduct; }
            set {
                _wProduct = value;
                OnPropertyChanged("wProduct");
            }
        }

        private bool _wCurrCode = true;
        public bool wCurrCode {
            get { return _wCurrCode; }
            set {
                _wCurrCode = value;
                OnPropertyChanged("wCurrCode");
            }
        }

        private bool _wRollingKey = true;
        public bool wRollingKey {
            get { return _wRollingKey; }
            set {
                _wRollingKey = value;
                OnPropertyChanged("wRollingKey");
            }
        }

        private bool _wWinLoss = true;
        public bool wWinLoss {
            get { return _wWinLoss; }
            set {
                _wWinLoss = value;
                OnPropertyChanged("wWinLoss");
            }
        }

        private bool _wInDateTime = true;
        public bool wInDateTime {
            get { return _wInDateTime; }
            set {
                _wInDateTime = value;
                OnPropertyChanged("wInDateTime");
            }
        }

        private bool _wInTouchStatus = true;
        public bool wInTouchStatus {
            get { return _wInTouchStatus; }
            set {
                _wInTouchStatus = value;
                OnPropertyChanged("wInTouchStatus");
            }
        }
        public event PropertyChangedEventHandler PropertyChanged;

        private void OnPropertyChanged(string propertyName) {
            PropertyChangedEventHandler changed = PropertyChanged;
            if (changed != null) changed(this, new PropertyChangedEventArgs(propertyName));
        }

    }




}
