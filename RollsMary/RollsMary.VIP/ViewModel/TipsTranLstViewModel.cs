using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Global.OptionLst;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using RollsMary.VIP.Service;
using RollsMary.VIP.View;
using RollsMary.VIP.VIPService;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.VIP.ViewModel {
    public class TipsTranLstViewModel : ViewModelBase {
        //Cleanup Action
        public override void Cleanup() {
            //Clean all the vm which u use in this vm

            _UcAgentVM.Cleanup();
            _UcStaffVM.Cleanup();

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<TipsTranLstViewModel>(TypeKey);
            //  GalaSoft.MvvmLight.Messaging.Messenger.Default.Unregister<ChartDisplayModelMessage>(this, OnCreatePageFromChart);
        }

        public TipsTranLstViewModel(IVIPRepository pRepository) {
            __repository = pRepository;
            ShowFilterCommand = new RelayCommand(ShowFilter);
        }

        #region "private properties"
        private IVIPRepository __repository;

        #endregion "private properties"

        public RelayCommand ShowFilterCommand { get; private set; }

        private ObservableCollection<GetTipsTranFilterResult> _DataSet_TipsTran_Display;
        public ObservableCollection<GetTipsTranFilterResult> DataSet_TipsTran_Display {
            get { return _DataSet_TipsTran_Display; }
            set { Set(() => DataSet_TipsTran_Display, ref _DataSet_TipsTran_Display, value); }
        }

        private ObservableCollection<GetTipsTranFilterResult> _DataSet_TipsTran;
        public ObservableCollection<GetTipsTranFilterResult> DataSet_TipsTran {
            get { return _DataSet_TipsTran; }
            set { Set(() => DataSet_TipsTran, ref _DataSet_TipsTran, value); }
        }

        private RelayCommand<object> __SetSortingCommand;

        public RelayCommand<object> SetSortingCommand {
            get {
                if (__SetSortingCommand == null) {
                    __SetSortingCommand = new RelayCommand<object>((param) => OnSetSortingCommand(param));
                }
                return __SetSortingCommand;
            }
        }

        private UcPagerViewModel _UcPagerVM;

        public UcPagerViewModel UcPagerVM {
            get {
                if (_UcPagerVM == null) {
                    _UcPagerVM = new UcPagerViewModel();
                    _UcPagerVM.UseNewStyle = true;
                    //_UcPagerVM.PageSize = 40;
                    _UcPagerVM.PageSize = 10;
                    _UcPagerVM.PropertyChanged += UcPagerVM_PropertyChanged;
                }
                return _UcPagerVM;
            }
        }

        //private SearchPanelViewModel _spvm;
        //public SearchPanelViewModel SearchPanelVM {
        //    get {
        //        if (_spvm == null) {
        //            _spvm = new SearchPanelViewModel();
        //            _spvm.SearchPanelModel = new List<Base.Model.SearchPanelModel>();
        //            _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = TipsTranOptLst.OptionsAll, pUcList_ItemListName = Lang.global_txtStatus, pUcList_ShowType = UcListShowType.ComboBox });

        //            _spvm.SearchPanelModel.Add(new SearchPanelModel {
        //                pControl = SearchControl.Date,
        //                pSeq = 2,
        //                pVisibility = true,
        //                pDateIsShowDate = false,
        //                pDateIsShowYear = false,
        //                pDateIsShowYearMth = true,
        //                pDate_YearMthText = Lang.wYearMth,
        //            });
        //            _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Text2, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.txtQueryOrderNo });
        //            //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Location, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.txtQueryRegion });
        //            _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList2, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = RegionOptLst.OptionsAll, pUcList_ItemListName = Lang.txtQueryRegion, pUcList_ShowType = UcListShowType.ComboBox });
        //            _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCode, pSeq = 5, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.txtAgentAccount });
        //            _spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UsrId, pSeq = 99, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pText_Text = Lang.txtUsrAccount });

        //            _spvm.UcDateVM.HasAllYearMthLst = true;
        //        }
        //        return _spvm;
        //    }
        //}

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

        private UcDateViewModel _UcDateTimePeriodVM;
        public UcDateViewModel UcDateTimePeriodVM {
            get {
                //Load when using control
                if (_UcDateTimePeriodVM == null) {
                    _UcDateTimePeriodVM = new UcDateViewModel();
                    _UcDateTimePeriodVM.IsShowYearMth = true;
                    _UcDateTimePeriodVM.IsShowYearMthText = false;

                    //_UcAgentCodeVM.PropertyChanged += _UcAgentCodeVM_PropertyChanged;
                }
                return _UcDateTimePeriodVM;
            }
        }

        private List<Option> _TeamFollowStaff = new List<Option>();
        public List<Option> TeamFollowStaff {
            get {
                return _TeamFollowStaff;
            }
            set { Set(() => TeamFollowStaff, ref _TeamFollowStaff, value); }
        }

        private UcDepartmentViewModel _UcTeamMemberVM;
        public UcDepartmentViewModel UcTeamMemberVM {
            get {
                //Load when using control
                if (_UcTeamMemberVM == null) {
                    _UcTeamMemberVM = new UcDepartmentViewModel();

                }
                return _UcTeamMemberVM;
            }
        }

        private UcUserViewModel _UcStaffVM;
        public UcUserViewModel UcStaffVM {
            get {
                if (_UcStaffVM == null) {
                    _UcStaffVM = new UcUserViewModel();
                    // _UcStaffVM.PropertyChanged += _UcStaffVM_PropertyChanged;
                    _UcStaffVM.wDeptFilter = "HOUSEKEEPER";
                    //_UcStaffVM.UsrDataLst = _UcStaffVM.UsrDataLst.Where(a => a.wDept == "HOUSEKEEPER").ToList();
                    //_UcStaffVM.UsrDataFullLst = _UcStaffVM.UsrDataFullLst.Where(a => a.wDept == "HOUSEKEEPER").ToList();
                }
                return _UcStaffVM;
            }
            set {
                Set(() => UcStaffVM, ref _UcStaffVM, value);
            }
        }


        private string _sort = "_Desc";
        public string Sort { get { return _sort; } set { Set(() => Sort, ref _sort, value); } }


        private string _wSearch_Region = "";
        public string wSearch_Region { get { return _wSearch_Region; } set { Set(() => wSearch_Region, ref _wSearch_Region, value); } }

        private string _wSearch_RefNo = "";
        public string wSearch_RefNo { get { return _wSearch_RefNo; } set { Set(() => wSearch_RefNo, ref _wSearch_RefNo, value); } }

        private long? _wStaffId = 0;
        public long? wStaffId { get { return _wStaffId; } set { Set(() => wStaffId, ref _wStaffId, value); } }

        private string _wTipsTranStatus = "";
        public string wTipsTranStatus { get { return _wTipsTranStatus; } set { Set(() => wTipsTranStatus, ref _wTipsTranStatus, value); } }

        private bool __IsShowFilter = true;
        public bool IsShowFilter {
            get { return __IsShowFilter; }
            set {
                Set(() => IsShowFilter, ref __IsShowFilter, value);
            }
        }


        private ICommand __AddTipsTranCommand;
        public ICommand AddTipsTranCommand {
            get {
                if (__AddTipsTranCommand == null) {
                    __AddTipsTranCommand = new RelayCommand<object>((param) => AddTipsTranCommandAction());
                }
                return __AddTipsTranCommand;
            }
        }

        private ICommand _EditTipsTranCommand;
        public ICommand EditTipsTranCommand {
            get {
                if (_EditTipsTranCommand == null) {
                    _EditTipsTranCommand = new RelayCommand<GetTipsTranFilterResult>((param) => EditTipsTranCommandAction(param));
                }
                return _EditTipsTranCommand;
            }
        }

        private ICommand _DelCommand;

        public ICommand DelCommand {
            get {
                if (_DelCommand == null) {
                    _DelCommand = new RelayCommand<GetTipsTranFilterResult>((param) => DeleteTipsTranCommandAction(param));
                }
                return _DelCommand;
            }
        }




        #region "public function"
        public override void Set_ViewModel() {
            FunctionCd = ViewModelCode.TIPSTRANLST;
            ModuleTitle = Lang.txtTipsTranRecord;
            TitleName = Lang.txtTipsTranRecord;

            base.Set_ViewModel();
        }

        public override void Preload() {
            // Run_Base_Command(CommandLst.SearchCommand);
            InitControl();
            //LoadData();
            base.Preload();
        }


        public override void Run_AddCommand() {
            AddTipsTranCommandAction();
            base.Run_AddCommand();
        }


        public override void Run_SearchCommand() {
            LoadData(true);
            base.Run_SearchCommand();
        }

        public override void Run_ResetCommand() {
            //SearchPanelVM.Reset();
            // Cleanup();

            _UcDateTimePeriodVM.wDate = DateTime.Now;
            RaisePropertyChanged("UcDateTimePeriodVM");
            UcAgentVM = null;
            UcStaffVM = null;

            wSearch_RefNo = "";
            wSearch_Region = "";
            wTipsTranStatus = "";

            //LoadData();
            base.Run_ResetCommand();
        }

        public override void Run_ExportCommand() {
            OnExportCommand();
            base.Run_ExportCommand();
        }

        public override void OnChild_Closed(string pFunctionCd, PopupResultType pRtnType, ModelBase pRtn) {
            //LoadData();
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
            TeamFollowStaff.Add(new Option {
                KeyID = 0,
                Title = Lang.txtAll
            });

            foreach (var item in UcTeamMemberVM.AllTeamMemberResult.Where(x => x.wDept == "HOUSEKEEPER").Select(i => new { i.wUsrRID, i.wCName }).Distinct()) {
                TeamFollowStaff.Add(new Option {
                    KeyID = item.wUsrRID ?? 0,
                    Title = item.wCName
                });
            }
        }


        private async void LoadData(bool isSearch = false) {

            try {
                IsBusy = true;

                GetTipsTranFilterRt _rt = new GetTipsTranFilterRt() {
                    wYearMth = null,
                    wRefNo = null,
                    wRegion = null,
                    wTipsTranAgentID = 0,
                    wTipsTranUsrID = 0,
                    wStatus = null
                };
                if (isSearch) {
                    //string search_YearMth = null;
                    //if (UcDateTimePeriodVM.wYear != DateTime.UtcNow.AddHours(8).Year.ToString() || UcDateTimePeriodVM.wMonth != DateTime.UtcNow.AddHours(8).Month.ToString().PadLeft(2, '0')) {
                    //    search_YearMth = UcDateTimePeriodVM.wYearMth;
                    //}

                    string search_YearMth = UcDateTimePeriodVM.wYearMth;
                    string search_RefNo = string.IsNullOrEmpty(wSearch_RefNo) ? null : wSearch_RefNo;
                    string search_Region = string.IsNullOrEmpty(wSearch_Region) ? null : wSearch_Region;
                    string search_AgentID = string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn) ? "0" : UcAgentVM.wAgentCodeIn;
                    string search_Status = string.IsNullOrEmpty(wTipsTranStatus) ? null : wTipsTranStatus;

                    _rt.wYearMth = search_YearMth;
                    _rt.wRefNo = search_RefNo;
                    _rt.wRegion = search_Region;
                    _rt.wTipsTranAgentID = Int32.Parse(search_AgentID);
                    _rt.wTipsTranUsrID = UcStaffVM.wUsrRid ?? 0;
                    _rt.wStatus = search_Status;

                }



                GetTipsTranFilterRp _rp = await __repository.GetTipsTranFilter(_rt);
                if (_rp.msg == "OK") {
                    if (_rp.wRecordCount > 0) {

                        ObservableCollection<GetTipsTranFilterResult> dataLst = new ObservableCollection<GetTipsTranFilterResult>(_rp.wLst);
                        foreach (GetTipsTranFilterResult data in dataLst) {
                            data.wStatus_display = TipsTranOptLst.OptionsAll.Where(a => a.Key == data.wStatus.ToString()).Select(a => a.Title).FirstOrDefault();
                            data.wPaymentMethod_display = PaymentMethodOptLst.OptionsAll.Where(a => a.Key == data.wPaymentMethod).Select(a => a.Title).FirstOrDefault();

                            data.wAgentLst_Display_ToolTips_Count_display = "+" + data.wAgentLst_Display_ToolTips_Count.ToString();
                            data.wUsrLst_Display_ToolTips_Count_display = "+" + data.wUsrLst_Display_ToolTips_Count.ToString();
                        }
                        DataSet_TipsTran = DataSet_TipsTran_Display = dataLst;
                        UcPagerVM.RecordCount = _rp.wRecordCount.GetValueOrDefault();
                        DataSetFilter(DataSet_TipsTran_Display);
                    } else {
                        if (DataSet_TipsTran != null) {
                            DataSet_TipsTran_Display.Clear();
                        }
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

        private void OnSetSortingCommand(object pData) {

            if (pData.ToString() == this.Sort.Replace("_Desc", "")) {
                if (this.Sort.Contains("_Desc"))
                    this.Sort = pData.ToString();
                else
                    this.Sort = pData.ToString() + "_Desc";

            } else {
                this.Sort = pData.ToString();
            }

            DataSetFilter(DataSet_TipsTran, true);
        }

        private void DataSetFilter(ObservableCollection<GetTipsTranFilterResult> pDataSet_AgentLst_FULL, bool pIsReload = false) {
            if (pDataSet_AgentLst_FULL != null) {

                var sortkey = typeof(GetTipsTranFilterResult).GetProperty(Sort.Replace("_Desc", ""));

                if (sortkey == null) {
                    sortkey = typeof(GetTipsTranFilterResult).GetProperty("wCurDateTime");
                }

                //if (!string.IsNullOrEmpty(AgentListStr)) {
                //    List<String> _agentList = AgentListStr.Split(',').ToList();
                //    DataSet_TipsTran = new ObservableCollection<GetTipsTranFilterResult>(pDataSet_AgentLst_FULL.Where(p => _agentList.Contains(p.wAgentCodeIn)));
                //} else {
                //if (pIsReload) {
                //    DataSet_TipsTran = new ObservableCollection<GetTipsTranFilterResult>(DataSet_TipsTran);
                //} else {
                //    DataSet_TipsTran.Clear();
                //    UcPagerVM.RecordCount = 0;
                //    return;
                //}
                //if (DataSet_AgentLst != null)
                //  DataSet_AgentLst.Clear();
                //}

                //  UcPagerVM.RecordCount = DataSet_TipsTran.Count;

                if (Sort.Contains("_Desc")) {
                    DataSet_TipsTran_Display = new ObservableCollection<GetTipsTranFilterResult>(DataSet_TipsTran.OrderByDescending(o => sortkey.GetValue(o, null)).Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));
                } else {
                    DataSet_TipsTran_Display = new ObservableCollection<GetTipsTranFilterResult>(DataSet_TipsTran.OrderBy(o => sortkey.GetValue(o, null)).Skip((UcPagerVM.PageNum - 1) * UcPagerVM.PageSize).Take(UcPagerVM.PageSize));
                }

                // SelectedDataSetAgent = DataSet_TipsTran.FirstOrDefault();
            }
        }

        private void UcPagerVM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (e.PropertyName == "SortParam")
                Sort = _UcPagerVM.SortParam;

            switch (e.PropertyName) {
                case "PageNum":
                case "PageSize":
                case "SortParam":
                    DataSetFilter(DataSet_TipsTran, true);
                    break;
            }
        }

        private void AddTipsTranCommandAction() {
            //CreatePopup(typeof(TipsTranDtlView).Module.Name, typeof(TipsTranDtlView).FullName, FunctionCd, new ModelBase() {
            //    bActionType = ActionType.INSERT
            //}, true, ActionType.INSERT);


            ActionType _at = ActionType.INSERT;
            ModelBase _ModelBaseData = new ModelBase() {
                bActionType = ActionType.INSERT
            };
            CreatePopupCustom(typeof(TipsTranDtlView), TypeKey, _ModelBaseData, true, _at, true, false, false, ScrollBarVisibility.Disabled, Lang.txtCreateTipsTranRecord);

        }

        private void EditTipsTranCommandAction(GetTipsTranFilterResult pObject) {
            //CreatePopup(typeof(TipsTranDtlView).Module.Name, typeof(TipsTranDtlView).FullName, FunctionCd, new ModelBase() {
            //    bActionType = ActionType.UPDATE,
            //    bData = pObject

            //}, true, ActionType.UPDATE);

            ActionType _at = ActionType.UPDATE;
            ModelBase _ModelBaseData = new ModelBase() {
                bActionType = ActionType.UPDATE,
                bData = pObject
            };
            CreatePopupCustom(typeof(TipsTranDtlView), TypeKey, _ModelBaseData, true, _at, true, false, false, ScrollBarVisibility.Disabled, Lang.txtEditTipsTranRecord);

        }

        private void DeleteTipsTranCommandAction(GetTipsTranFilterResult pObject) {

            //ActionType _at = ActionType.UPDATE;
            //ModelBase _ModelBaseData = new ModelBase() {
            //    bActionType = ActionType.UPDATE,
            //    bData = pObject
            //};
            //CreatePopupCustom(typeof(TipsTranDtlView), TypeKey, _ModelBaseData, true, _at, true, false, false, ScrollBarVisibility.Disabled, Lang.txtEditTipsTranRecord);


            SetTipsTranRp _rp = null;
            SetTipsTranRt _rt = new SetTipsTranRt() {
                pRowID = pObject.RowID,
                pStatus = 'D'
            };

            _rp = __repository.SetTipsTran(_rt, false, 'D');

            if (_rp.msg == "OK") {
                ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                LoadData();
                // base.Run_CloseCommand();
            } else {
                ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _rp.msg);
            }

        }


        private void OnExportCommand() {
            string search_YearMth = null;
            if (UcDateTimePeriodVM.wYear != DateTime.UtcNow.AddHours(8).Year.ToString() || UcDateTimePeriodVM.wMonth != DateTime.UtcNow.AddHours(8).Month.ToString().PadLeft(2, '0')) {
                search_YearMth = UcDateTimePeriodVM.wYearMth;
            }


            string search_RefNo = string.IsNullOrEmpty(wSearch_RefNo) ? null : wSearch_RefNo;
            string search_Region = string.IsNullOrEmpty(wSearch_Region) ? null : wSearch_Region;
            string search_AgentID = string.IsNullOrEmpty(UcAgentVM.wAgentCodeIn) ? "0" : UcAgentVM.wAgentCodeIn;

            string search_Status = string.IsNullOrEmpty(wTipsTranStatus) ? null : wTipsTranStatus;

            String strExtend = string.Format("pReport={0}&pYearMth={1}&pRefNo={2}&pRegion={3}&pTipsTranUsrID={4}&pTipsTranAgentID={5}&pStatus={6}",
                                             "VIPTIPSTRANRPT",
                                             search_YearMth,
                                             search_RefNo,
                                             search_Region,
                                             UcStaffVM.wUsrRid ?? 0,
                                             search_AgentID,
                                             search_Status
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



        #endregion
    }
}
