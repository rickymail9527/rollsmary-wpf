using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel.UserControls;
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
using System.Linq;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.VIP.ViewModel {

    public class RollTranInTouchLstViewModel : RollsMary.Base.ViewModel.ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            UcAgentVM.Cleanup();
            UcDateVM.Cleanup();
            wSelectedInTouchStatus = "";

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<RollTranInTouchLstViewModel>(TypeKey);
            //  GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }



        #region "private properties"
        private IVipRepository __repository;

        public RelayCommand ShowFilterCommand { get; private set; }

        #endregion "private properties"

        public RollTranInTouchLstViewModel(IVipRepository pRepository) {
            __repository = pRepository;
            ShowFilterCommand = new RelayCommand(ShowFilter);
        }


        private RelayCommand<object> __SetSortingCommand;

        public RelayCommand<object> SetSortingCommand {
            get {
                if (__SetSortingCommand == null) {
                    //   __SetSortingCommand = new RelayCommand<object>((param) => OnSetSortingCommand(param));
                }
                return __SetSortingCommand;
            }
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


        private UcDateViewModel _UcDateVM;

        public UcDateViewModel UcDateVM {
            get {
                if (_UcDateVM == null) {
                    _UcDateVM = new UcDateViewModel();
                    _UcDateVM.IsShowDate = true;
                    _UcDateVM.wDate = LoginInfo.wPlaceDate;
                    //_UcAgentVM.vis
                    _UcDateVM.wDateText = Lang.wInDateTime + " : ";
                }
                return _UcDateVM;
            }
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




        private RelayCommand<object> __ShowLogCommand;
        public RelayCommand<object> ShowLogCommand {
            get {
                if (__ShowLogCommand == null) {
                    __ShowLogCommand = new RelayCommand<object>((param) => OnShowLog(param));
                }
                return __ShowLogCommand;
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


        #region "public function"
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.ROLLTRANINTOUCHLST;
            ModuleTitle = Lang.typeROLLTRANINTOUCHLST_Core;
            TitleName = Lang.typeROLLTRANINTOUCHLST_Core;
            base.Set_ViewModel();
        }

        public override void Preload() {
            // Run_Base_Command(CommandLst.SearchCommand);
            LoadData();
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
            Cleanup();
            LoadData();
            base.Run_ResetCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            if (pRtnType == PopupResultType.Success) {
                Run_SearchCommand();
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
        }

        private async void LoadData(bool isSearch = false) {

            try {
                IsBusy = true;

                GetRollTranInTouchLstRt _rt = new GetRollTranInTouchLstRt();

                if (isSearch) {
                    _rt = new GetRollTranInTouchLstRt() {
                        pCompNo = int.Parse(wCompanyValue),
                        pAgentCodeIn = UcAgentVM.wAgentCodeIn,
                        pInDate = UcDateVM.wDate == LoginInfo.wPlaceDate ? null : UcDateVM.wDate,
                        pStatus = string.IsNullOrEmpty(wSelectedInTouchStatus) ? null : wSelectedInTouchStatus
                    };
                } else {
                    _rt = new GetRollTranInTouchLstRt() {
                        pCompNo = 0,
                        pAgentCodeIn = null,
                        pInDate = null,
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
            String strExtend = string.Format("pReport={0}&pCompNo={1}&pAgentCodeIn={2}&pInDate={3}&pStatus={4}",
                                             "ROLLTRANINTOUCHRPT",
                                             wCompanyValue,
                                             UcAgentVM.wAgentCodeIn,
                                             UcDateVM.wDate == LoginInfo.wPlaceDate ? DateTime.MinValue : UcDateVM.wDate,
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

        //private void OnSetSortingCommand(object pSortObj) {


        //    string _OrderByStr = (pSortObj as object[])[0].ToString();



        //    //IsBusy = true;

        //    ClearSorting(_OrderByStr, SortingLst);

        //    switch (_OrderByStr) {
        //        case "wAgentCode":

        //            SortingLst.wAgentCodeDesc = !SortingLst.wAgentCodeDesc;
        //            if (SortingLst.wAgentCodeDesc) {
        //                GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wAgentCode_Display).ToList();
        //            } else {
        //                GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wAgentCode_Display).ToList();
        //            }
        //            break;
        //        case "wCName":

        //            SortingLst.wCNameDesc = !SortingLst.wCNameDesc;
        //            if (SortingLst.wCNameDesc) {
        //                GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wAgentCName).ToList();
        //            } else {
        //                GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wAgentCName).ToList();
        //            }
        //            break;
        //        case "wAgentType":

        //            SortingLst.wAgentTypeDesc = !SortingLst.wAgentTypeDesc;
        //            if (SortingLst.wAgentTypeDesc) {
        //                GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wAgentType).ToList();
        //            } else {
        //                GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wAgentType).ToList();
        //            }
        //            break;
        //        case "wTouchType":

        //            SortingLst.wTouchTypeDesc = !SortingLst.wTouchTypeDesc;
        //            if (SortingLst.wTouchTypeDesc) {
        //                GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wTouchTypeTitle).ToList();
        //            } else {
        //                GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wTouchTypeTitle).ToList();
        //            }
        //            break;
        //        case "wServiceCategory":

        //            SortingLst.wServiceCategoryDesc = !SortingLst.wServiceCategoryDesc;
        //            if (SortingLst.wServiceCategoryDesc) {
        //                GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wServiceCategory).ToList();
        //            } else {
        //                GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wServiceCategory).ToList();
        //            }
        //            break;
        //        case "wServiceSubCategory":

        //            SortingLst.wServiceSubCategoryDesc = !SortingLst.wServiceSubCategoryDesc;
        //            if (SortingLst.wServiceSubCategoryDesc) {
        //                GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wServiceSubCategory).ToList();
        //            } else {
        //                GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wServiceSubCategory).ToList();
        //            }
        //            break;
        //        case "wIsCrossBorder":

        //            SortingLst.wIsCrossBorderDesc = !SortingLst.wIsCrossBorderDesc;
        //            if (SortingLst.wIsCrossBorderDesc) {
        //                GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wIsCrossBorder).ToList();
        //            } else {
        //                GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wIsCrossBorder).ToList();
        //            }
        //            break;
        //        case "wUsrName":

        //            SortingLst.wUsrNameDesc = !SortingLst.wUsrNameDesc;
        //            if (SortingLst.wUsrNameDesc) {
        //                GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wUsrName).ToList();
        //            } else {
        //                GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wUsrName).ToList();
        //            }
        //            break;

        //        case "wStatus":

        //            SortingLst.wStatusDesc = !SortingLst.wStatusDesc;
        //            if (SortingLst.wStatusDesc) {
        //                GetVIPServiceList = GetVIPServiceList.OrderByDescending(x => x.wStatus).ToList();
        //            } else {
        //                GetVIPServiceList = GetVIPServiceList.OrderBy(x => x.wStatus).ToList();
        //            }
        //            break;


        //    }

        //    IsBusy = false;
        //}

        //private void ClearSorting(string pOrderStr, SortingList pSortList) {
        //    if (pOrderStr != "wCompNo") pSortList.wAgentCodeDesc = true;
        //    if (pOrderStr != "wCName") pSortList.wCNameDesc = true;
        //    if (pOrderStr != "wAgentType") pSortList.wAgentTypeDesc = true;
        //    if (pOrderStr != "wTouchType") pSortList.wTouchTypeDesc = true;
        //    if (pOrderStr != "wServiceCategory") pSortList.wServiceCategoryDesc = true;
        //    if (pOrderStr != "wServiceSubCategory") pSortList.wServiceSubCategoryDesc = true;
        //    if (pOrderStr != "wIsCrossBorder") pSortList.wIsCrossBorderDesc = true;
        //    if (pOrderStr != "wUsrName") pSortList.wUsrNameDesc = true;
        //    if (pOrderStr != "wStatus") pSortList.wStatusDesc = true;
        //}

        private void OnEditInTouch(object param) {
            //Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = param, bActionType = _at, bPageActionType = _at }, ViewModelCode.ROLLTRANINTOUCHDTL);

            CreatePopup(typeof(RollTranInTouchDtlView).Module.Name, typeof(RollTranInTouchDtlView).FullName, FunctionCd, new ModelBase() {
                bActionType = ActionType.UPDATE,
                bData = param
            }, true, ActionType.UPDATE);

        }

        private void OnAddInTouch_Record(object param) {
            //ActionType _at = ActionType.INSERT;
            //Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bActionType = _at, bPageActionType = _at }, ViewModelCode.ROLLTRANINTOUCHDTL);
            GetRollTranInTouchLstResult data = param as GetRollTranInTouchLstResult;

            CreatePopup(typeof(RollTranInTouchDtlView).Module.Name, typeof(RollTranInTouchDtlView).FullName, FunctionCd, new ModelBase() {
                bActionType = ActionType.INSERT,
                bAgentCodeIn = data.wAgentCodeIn,
                bData = param
            }, true, ActionType.INSERT);

        }

        private void OnAddInTouch() {
            CreatePopup(typeof(RollTranInTouchDtlView).Module.Name, typeof(RollTranInTouchDtlView).FullName, FunctionCd, new ModelBase() {
                bActionType = ActionType.INSERT,
                bAgentCodeIn = string.Empty
            }, true, ActionType.INSERT);

        }



        #endregion


    }

}

