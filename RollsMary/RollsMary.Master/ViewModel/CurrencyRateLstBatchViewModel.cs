using GalaSoft.MvvmLight.Command;
using RollsMary.Base.Model;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Master.MasterService;
using RollsMary.Master.Service;
using RollsMary.Master.View;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace RollsMary.Master.ViewModel {
    public class CurrencyRateLstBatchViewModel : RollsMary.Base.ViewModel.ViewModelBase {

        public override void Cleanup() {
            //Clean all the vm which u use in this vm
            //if (__ucPagerVM != null) {
            //   // __ucPagerVM.PropertyChanged -= __ucPagerVM_PropertyChanged;
            //    __ucPagerVM.Cleanup();
            //}
            //__ucPagerVM = null;

            __searchPanelVM.Cleanup();
            __searchPanelVM = null;

            base.Cleanup();

            GalaSoft.MvvmLight.Ioc.SimpleIoc.Default.Unregister<CurrencyRateLstBatchViewModel>(TypeKey);
        }

        #region private properties
        private IMasterRepository __repository;
        #endregion private properties

        private RelayCommand<object> __SortingCommand;

        public RelayCommand<object> SortingCommand {
            get {
                if (__SortingCommand == null) {
                    __SortingCommand = new RelayCommand<object>((param) => OnSortingCommand(param));
                }
                return __SortingCommand;
            }
        }

      
        #region requests
        #endregion requests

        //Constructor
        public CurrencyRateLstBatchViewModel(IMasterRepository pRepository) {
            __repository = pRepository;
        }

        #region commands
        private RelayCommand<object> __editGrid;
        public RelayCommand<object> editGrid {
            get {
                if (__editGrid == null) {
                    __editGrid = new RelayCommand<object>((pRecord) => EditData(pRecord));
                }
                return __editGrid;
            }
        }

        private RelayCommand<object> __exportCommand;
        public RelayCommand<object> ExportCommand {
            get {
                if (__exportCommand == null) {
                    __exportCommand = new RelayCommand<object>((pListView) => OnExportCommand(pListView));
                }
                return __exportCommand;
            }
        }

        private RelayCommand<object> __exportAllCommand;
        public RelayCommand<object> ExportAllCommand {
            get {
                if (__exportAllCommand == null) {
                    __exportAllCommand = new RelayCommand<object>((pListView) => OnExportAllCommand(pListView));
                }
                return __exportAllCommand;
            }
        }
        #endregion commands

        #region getters and setters
        private SearchPanelViewModel __searchPanelVM;
        public SearchPanelViewModel SearchPanelVM {
            get {
                if (__searchPanelVM == null) {
                    __searchPanelVM = new SearchPanelViewModel(this.FunctionCd);
                    __searchPanelVM.SearchPanelModel = new List<Base.Model.SearchPanelModel>();

                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.AgentCodeIn, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //_spvm.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Location, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //__searchPanelVM.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    //__searchPanelVM.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.DateTimePeriod, pSeq = 4, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    __searchPanelVM.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.CurrCode, pSeq = 1, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });
                    __searchPanelVM.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.UcList1, pSeq = 2, pVisibility = true, pParentPanel = ParentPanel.NormalPanel, pUcList_ItemList = Share.Global.OptionLst.DateOrYearMthOptLst.Options, pUcList_ItemListName = null });
                    __searchPanelVM.SearchPanelModel.Add(new SearchPanelModel { pControl = SearchControl.Date, pSeq = 3, pVisibility = true, pParentPanel = ParentPanel.NormalPanel });

                    __searchPanelVM.UcList1VM.PropertyChanged += UcList1VM_PropertyChanged;
                    SetInitSearchPanel();
                    Set_CommandEnable(CommandLst.ResetCommand, true);
                }
                return __searchPanelVM;
            }
            private set {
                __searchPanelVM = value;
            }
        }

        private DataList<GetCurrencyRateResult> __currencyRateDataList;
        public DataList<GetCurrencyRateResult> CurrencyRateDataList {
            get {
                return __currencyRateDataList;
            }
            set {
                Set(() => CurrencyRateDataList, ref __currencyRateDataList, value);
            }
        }

        private ICommand __DelCommand;

        public ICommand DelCommand {
            get {
                if (__DelCommand == null) {
                    __DelCommand = new RelayCommand<object>((param) => Del_Data((GetCurrencyRateResult)param));
                }
                return __DelCommand;
            }
        }

        private int group_num = 0;
        List<string> ignoreAttribute = new List<string>() {
            "UcDateVM1",
            "UcDateVM2",
            "_UcDateVM1",
            "_UcDateVM2",
        };

        private string __HideColumns = "30";

        public string HideColumns { get { return __HideColumns; } set { Set(() => HideColumns, ref __HideColumns, value); } }

        #endregion

        #region public functions
        public override void Set_ViewModel() {
            FunctionCd = Share.Global.Constants.ViewModelCode.CURRENCY_RATE_LST_BATCH;
            TitleName = Lang.typeCURRENCY_RATE_LST_Batch_Core;
            //@@ModuleTitle = this.TitleName;
            base.Set_ViewModel();
        }

        public override void Preload() {
            base.Preload();
        }

        public override void Run_ResetCommand() {
            SearchPanelVM.Reset();
            SetInitSearchPanel();
            Run_Base_Command(CommandLst.SearchCommand);
            base.Run_ResetCommand();
        }

        public override bool Before_SearchCommand() {
            SearchStr = __searchPanelVM.GetSearchStr();
            return base.Before_SearchCommand();
        }

        public override void Run_SearchCommand() {
            SearchStr_Org = __searchPanelVM.GetSearchStr();
            LoadData();
            base.Run_SearchCommand();
        }

        public override void Run_AddCommand() {
            //ActionType _at = ActionType.INSERT;
            //Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = new GetCurrencyRateResult(), bActionType = _at });
            Insert_Data();
            base.Run_AddCommand();
        }

        public override bool Before_SaveCommand() {
            //Do Checking in Before Command, it will run before all action code checking
            foreach(var item in CurrencyRateDataList) {
                if ((item.IsDateChecked && item.UcDateVM1.wDate == null) || (item.IsYearMthChecked && string.IsNullOrEmpty(item.UcDateVM2.wYearMth)) || item.wToCurrCode == null || item.wToCurrCode == null) {
                    ShowMessage(DialogType.Caution, Lang.global_msgMissData);
                    return false;
                }
            }
            return base.Before_SaveCommand();
        }

        public override void Run_SaveCommand() {
            Save_Data();
            base.Run_SaveCommand();
        }
        #endregion public functions

        #region private functions
        private async void LoadData() {
            IsBusy = true;
            try {
                HideColumns = SearchPanelVM.UcList1VM.SelectedItem.Key == "Date" ? "4" : "3";

                GetCurrencyRateRp _u;
                if (SearchPanelVM.UcList1VM.SelectedItem.Key == "Date") {
                    //  _u = await __repository.GetCurrencyRate(SearchPanelVM.wCurrCode, SearchPanelVM.wToCurrCode, SearchPanelVM.UcDateVM.wDate, "", "DATE", "Y", UcPagerVM.PageSize, UcPagerVM.PageNum, UcPagerVM.SortParam);
                    _u = await __repository.GetCurrencyRate(SearchPanelVM.wCurrCode, SearchPanelVM.wToCurrCode, SearchPanelVM.UcDateVM.wDate, "", "DATE", "Y", 99999, 1, string.Empty);

                } else {
                    //  _u = await __repository.GetCurrencyRate(SearchPanelVM.wCurrCode, SearchPanelVM.wToCurrCode, null, SearchPanelVM.UcDateVM.wYearMth, "MONTH", "Y", UcPagerVM.PageSize, UcPagerVM.PageNum, UcPagerVM.SortParam);
                    _u = await __repository.GetCurrencyRate(SearchPanelVM.wCurrCode, SearchPanelVM.wToCurrCode, null, SearchPanelVM.UcDateVM.wYearMth, "MONTH", "Y", 99999, 1, string.Empty);
                }
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        List<GetCurrencyRateResult> tmpData = new List<GetCurrencyRateResult>(_u.wLst);

                        foreach (GetCurrencyRateResult data in tmpData) {
                            if (data.wType == "DATE") {
                                data.IsDateChecked = true;
                                data.IsYearMthChecked = false;
                                data.IsDateEnabled = true;
                                data.IsYearMthEnabled = false;
                                //data.IsDateVisible = Visibility.Visible;
                                //data.IsYearMthVisible = Visibility.Collapsed;
                                data.UcDateVM1.wDate = data.wDate;
                            } else if (data.wType == "MONTH") { //Month
                                data.IsDateChecked = false;
                                data.IsYearMthChecked = true;
                                data.IsDateEnabled = false;
                                data.IsYearMthEnabled = true;
                                //data.IsDateVisible = Visibility.Collapsed;
                                //data.IsYearMthVisible = Visibility.Visible;
                                // data.UcDateVM1.wDate = null;
                                data.UcDateVM2.wYearMth = data.wYearMth;
                            }
                        }

                        CurrencyRateDataList = new DataList<GetCurrencyRateResult>(tmpData);
                      
                        if (__searchPanelVM != null) {
                            __searchPanelVM.ShowShortSearchPanel();
                        }
                    } else {
                        if (CurrencyRateDataList != null)
                            CurrencyRateDataList.Clear();
                        else
                            CurrencyRateDataList = new DataList<GetCurrencyRateResult>();

                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }


        private async void ExportAll(ListView pListView) {
            IsBusy = true;
            try {
                GetCurrencyRateRp _u;
                if (SearchPanelVM.UcList1VM.SelectedItem.Key == "Date") {
                    _u = await __repository.GetCurrencyRate(SearchPanelVM.wCurrCode, SearchPanelVM.wToCurrCode, SearchPanelVM.UcDateVM.wDate, "", "DATE", "Y", 99999, 1, string.Empty);
                } else {
                    _u = await __repository.GetCurrencyRate(SearchPanelVM.wCurrCode, SearchPanelVM.wToCurrCode, null, SearchPanelVM.UcDateVM.wYearMth, "MONTH", "Y", 99999, 1, string.Empty);
                }
                if (_u.msg == "OK") {
                    if (_u.wRecordCount > 0) {
                        Share.Helper.Report.ExportToExcel.ExportFromListView<GetCurrencyRateResult>(pListView as ListView, _u.wLst);
                    } else {
                        ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                    }
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgError + "\n" + _u.msg);
                }
            } finally {
                IsBusy = false;
            }
        }

        private void EditData(object pRecord) {
            ActionType _at = ActionType.EDIT;
            Check_ActionCodeProcess(_at.ToString(), new ModelBase() { bData = pRecord, bActionType = _at });
        }

        private void OnExportCommand(object pListView) {
            if (pListView is ListView) {
                //Share.Helper.Report.ExportToExcel.Export<GetCurrencyRateResult>((pListView as ListView).ItemsSource.Cast<GetCurrencyRateResult>().ToList());
                Share.Helper.Report.ExportToExcel.ExportFromListView<GetCurrencyRateResult>(pListView as ListView);
            }
        }

        private void OnExportAllCommand(object pListView) {
            if (pListView is ListView) {
                ExportAll(pListView as ListView);
            }
        }

        void UcList1VM_PropertyChanged(object sender, System.ComponentModel.PropertyChangedEventArgs e) {
            if (SearchPanelVM.UcList1VM.SelectedItem.Key == "Date") {
                SearchPanelVM.UcDateVM.IsShowDate = true;
                SearchPanelVM.UcDateVM.IsShowYearMth = false;
            } else {
                SearchPanelVM.UcDateVM.IsShowYearMth = true;
                SearchPanelVM.UcDateVM.IsShowDate = false;
            }
        }

        private void SetInitSearchPanel() {
            __searchPanelVM.UcDateVM.wDate = null;
            __searchPanelVM.UcDateVM.wYearMth = LoginInfo.wYearMth;
            __searchPanelVM.UcDateVM.wDate = DateTime.Now;

            __searchPanelVM.UcList1VM.SelectedItem = __searchPanelVM.UcList1VM.ItemList.Where(x => x.Key == "Date").FirstOrDefault();
            SearchPanelVM.UcDateVM.IsShowDate = true;
            SearchPanelVM.UcDateVM.IsShowYearMth = false;
        }

        private void Insert_Data() {
            if (CurrencyRateDataList == null) {
                ShowMessage(DialogType.Error, Lang.msgPleaseEnterYearMthOrDate);
                return;
            }

            GetCurrencyRateResult newRecord;

            if (SearchPanelVM.UcList1VM.SelectedItem.Key == "Date") {
                newRecord = new GetCurrencyRateResult() {
                //    DeleteVisibility = Visibility.Visible,
                    RowID = 0,
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wCurrCode = "",
                    wCName = "",
                    wEName = "",
                    wPeriodCodeIn = "",
                    wDate = __searchPanelVM.UcDateVM.wDate,
                    wYearMth = null,
                    wType = "DATE",
                    wFxRate = 0,
                    wFxRateDivide = 0,
                    wToCurrCode = "",
                    wUpdBy = LoginInfo.wUserRid,
                    wUpdDt = DateTime.Now,
                    RecordState = "I",

                    IsDateChecked = true,
                    IsYearMthChecked = false,
                    IsDateEnabled = true,
                    IsYearMthEnabled = true,
                };
                newRecord.UcDateVM1.wDate = __searchPanelVM.UcDateVM.wDate;

            } else {
                newRecord = new GetCurrencyRateResult() {
                   // DeleteVisibility = Visibility.Visible,
                    RowID = 0,
                    wCompNo = LoginInfo.wCompNo,
                    wCageCodeIn = LoginInfo.wCageCodeIn,
                    wCurrCode = "",
                    wCName = "",
                    wEName = "",
                    wPeriodCodeIn = "",
                    wDate = null,
                    wYearMth = __searchPanelVM.UcDateVM.wYearMth,
                    wType = "MONTH",
                    wFxRate = 0,
                    wFxRateDivide = 0,
                    wToCurrCode = "",
                    wUpdBy = LoginInfo.wUserRid,
                    wUpdDt = DateTime.Now,
                    RecordState = "I",

                    IsDateChecked = false,
                    IsYearMthChecked = true,
                    IsDateEnabled = true,
                    IsYearMthEnabled = true,
                };
                newRecord.UcDateVM2.wYearMth = __searchPanelVM.UcDateVM.wYearMth;
            }
           
                CurrencyRateDataList.Insert(0, newRecord);
        }

        private void Save_Data(ActionType? bActionType = null) {
            try {
                IsBusy = true;
                List<GetCurrencyRateResult> UpdateData = new List<GetCurrencyRateResult>(CurrencyRateDataList.GetChangeOnIgnore(ignoreAttribute));
                foreach (GetCurrencyRateResult item in UpdateData) {

                    if (string.IsNullOrEmpty(item.wCurrCode) || string.IsNullOrEmpty(item.wToCurrCode) || item.wFxRate == 0 || item.wFxRateDivide == 0 || item.wCurrCode == item.wToCurrCode) {
                        ShowMessage(DialogType.Error, Lang.global_msgInfoInputMissing);
                        return;
                    }

                    if(item.wCurrCode == item.wToCurrCode) {
                        ShowMessage(DialogType.Error, Lang.msgCurrCodeSame);
                        return;
                    }


                    item.wUpdBy = UpdateUserRid ?? 0;
                    if (item.IsDateChecked) {
                        item.wType = "DATE";
                        item.wDate = item.UcDateVM1.wDate;
                        item.wYearMth = null;
                    } else {
                        item.wType = "MONTH";
                        item.wYearMth = item.UcDateVM2.wYearMth;
                        item.wDate = null;
                    }
                }

                

                SetCurrencyRateBatchRt _rt = new SetCurrencyRateBatchRt();
                _rt.pData = UpdateData.ToArray();

                SetCurrencyRateBatchRp _rp = __repository.SetCurrencyRateBatch(_rt);

                if (_rp.msg == "OK") {
                    LoadData();
                    ShowMessage(DialogType.Information, Lang.global_msgSuccess);
                } else {
                    ShowMessage(DialogType.Error, Lang.global_msgFail + _rp.msg);
                }

            } catch (Exception ex) {
                ShowMessage(DialogType.Error, Lang.global_msgError + ex.Message);
            } finally {
                IsBusy = false;
            }
        }


        private void Del_Data(GetCurrencyRateResult pItem) {
            CurrencyRateDataList.Remove(pItem);
        }


        bool sortByCurrCode = false;
        bool sortByToCurrCode = false;
        //bool sortByDate = false;
        //bool sortByyearMth = false;
        bool sortByFxRate = false;
        bool sortByFxRateDivide = false;
        bool sortByUpdByCName = false;

        private void OnSortingCommand(object pSortObj) {
            if (CurrencyRateDataList != null) {
                string _OrderByStr = (pSortObj as object[])[0].ToString();
                ResetSorting(_OrderByStr);
                switch (_OrderByStr) {
                    case "CurrCode":
                        sortByCurrCode = !sortByCurrCode;
                        if (sortByCurrCode) {
                            CurrencyRateDataList = new DataList<GetCurrencyRateResult>(CurrencyRateDataList.OrderBy(a => a.wCurrCode).ToList());
                        }else {
                            CurrencyRateDataList = new DataList<GetCurrencyRateResult>(CurrencyRateDataList.OrderByDescending(a => a.wCurrCode).ToList());
                        }
                        
                        RaisePropertyChanged("CurrencyRateDataList");
                        break;

                    case "wToCurrCode":
                        sortByToCurrCode = !sortByToCurrCode;
                        if (sortByToCurrCode) {
                            CurrencyRateDataList = new DataList<GetCurrencyRateResult>(CurrencyRateDataList.OrderBy(a => a.wToCurrCode).ToList());
                        } else {
                            CurrencyRateDataList = new DataList<GetCurrencyRateResult>(CurrencyRateDataList.OrderByDescending(a => a.wToCurrCode).ToList());
                        }

                        RaisePropertyChanged("CurrencyRateDataList");
                        break;

                    //case "wDate":
                    //    sortByDate = !sortByDate;
                    //    if (sortByDate) {
                    //        CurrencyRateDataList = new DataList<GetCurrencyRateResult>(CurrencyRateDataList.OrderBy(a => a.wDate).ToList());
                    //    } else {
                    //        CurrencyRateDataList = new DataList<GetCurrencyRateResult>(CurrencyRateDataList.OrderByDescending(a => a.wDate).ToList());
                    //    }

                    //    RaisePropertyChanged("CurrencyRateDataList");
                    //    break;

                    //case "wYearMth":
                    //    sortByCurrCode = !sortByCurrCode;
                    //    if (sortByCurrCode) {
                    //        CurrencyRateDataList = new DataList<GetCurrencyRateResult>(CurrencyRateDataList.OrderBy(a => a.wYearMth).ToList());
                    //    } else {
                    //        CurrencyRateDataList = new DataList<GetCurrencyRateResult>(CurrencyRateDataList.OrderByDescending(a => a.wYearMth).ToList());
                    //    }

                    //    RaisePropertyChanged("CurrencyRateDataList");
                    //    break;

                    case "wFxRate":
                        sortByFxRate = !sortByFxRate;
                        if (sortByFxRate) {
                            CurrencyRateDataList = new DataList<GetCurrencyRateResult>(CurrencyRateDataList.OrderBy(a => a.wFxRate).ToList());
                        } else {
                            CurrencyRateDataList = new DataList<GetCurrencyRateResult>(CurrencyRateDataList.OrderByDescending(a => a.wFxRate).ToList());
                        }

                        RaisePropertyChanged("CurrencyRateDataList");
                        break;

                    case "wFxRateDivide":
                        sortByFxRateDivide = !sortByFxRateDivide;
                        if (sortByFxRateDivide) {
                            CurrencyRateDataList = new DataList<GetCurrencyRateResult>(CurrencyRateDataList.OrderBy(a => a.wFxRateDivide).ToList());
                        } else {
                            CurrencyRateDataList = new DataList<GetCurrencyRateResult>(CurrencyRateDataList.OrderByDescending(a => a.wFxRateDivide).ToList());
                        }

                        RaisePropertyChanged("CurrencyRateDataList");
                        break;

                    case "wUpdByCName":
                        sortByUpdByCName = !sortByUpdByCName;
                        if (sortByUpdByCName) {
                            CurrencyRateDataList = new DataList<GetCurrencyRateResult>(CurrencyRateDataList.OrderBy(a => a.wUpdByCName).ToList());
                        } else {
                            CurrencyRateDataList = new DataList<GetCurrencyRateResult>(CurrencyRateDataList.OrderByDescending(a => a.wUpdByCName).ToList());
                        }

                        RaisePropertyChanged("CurrencyRateDataList");
                        break;
                }
            }
        }

        private void ResetSorting(string pOrderStr) {
            if (pOrderStr != "CurrCode") sortByCurrCode = false;
            if (pOrderStr != "wToCurrCode") sortByToCurrCode = false;
            if (pOrderStr != "wFxRate") sortByFxRate = false;
            if (pOrderStr != "wFxRateDivide") sortByFxRateDivide = false;
            if (pOrderStr != "wUpdByCName") sortByUpdByCName = false;
        }

        #endregion private functions
    }
}