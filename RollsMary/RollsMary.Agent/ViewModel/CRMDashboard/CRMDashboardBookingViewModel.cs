using GalaSoft.MvvmLight.Command;
using RollsMary.Agent.Model;
using RollsMary.Agent.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Base.ViewModel.UserControls;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace RollsMary.Agent.ViewModel.CRMDashboard {
    public class CRMDashboardBookingViewModel : MvvmObserver {
        #region private properties

        private IAgentRepository __repositoty;
        private string __currRefID;

        #endregion

        #region property

        private UcPagerViewModel __pageVM;
        public UcPagerViewModel PageVM {
            get {
                if (__pageVM == null) {
                    __pageVM = new UcPagerViewModel { PageSize = 20, PageNum = 1 };
                    __pageVM.PropertyChanged += (sender, e) => {
                        switch (e.PropertyName) {
                            case nameof(__pageVM.PageNum):
                                this.LoadData();
                                break;
                            default:
                                break;
                        }
                    };

                }
                return __pageVM;
            }
        }

        private DateTime __selectedStartDt = DateTime.Now.Date;
        public DateTime SelectedStartDt {
            get { return __selectedStartDt; }
            set { this.Set(() => SelectedStartDt, ref __selectedStartDt, value); }
        }

        private DateTime __selectedEndtDt = DateTime.Now.Date;
        public DateTime SelectedStartDate {
            get { return __selectedEndtDt; }
            set { this.Set(() => SelectedStartDate, ref __selectedEndtDt, value); }
        }

        private ObservableCollection<FilterModel> __filterLst;
        public ObservableCollection<FilterModel> FilterLst {
            get { return __filterLst ?? (__filterLst = new ObservableCollection<FilterModel>()); }
        }

        private ObservableCollection<GetBookingLstResult> __serviceBookingLst;
        public ObservableCollection<GetBookingLstResult> ServiceBookingLst {
            get { return __serviceBookingLst; }
            set { Set(() => ServiceBookingLst, ref __serviceBookingLst, value); }
        }

        #endregion

        #region ICommand     

        private ICommand __confirmCommand;
        public ICommand ConfirmCommand {
            get { return __confirmCommand ?? (__confirmCommand = new RelayCommand<object>(param => this.ConfirmData(param))); }
        }

        #endregion

        public override void Set_ViewModel() {
            this.FunctionCd = ViewModelCode.SERVICEBOOKINGLST;
            base.Set_ViewModel();
        }

        public CRMDashboardBookingViewModel(IAgentRepository pRepository) {
            this.__repositoty = pRepository;
            this.InitialDefaultFilter();
        }

        public async void OnLoaded(string RefID) {
            this.IsBusy = true;

            __currRefID = RefID;
            await this.LoadDropDownData();
            PageVM.PageNum = 1;

            this.IsBusy = false;
        }

        private async void LoadData() {
            this.IsBusy = true;
            try {
                var _rp = await Task.Factory.StartNew(() => this.LoadData(this.FilterLst.Select(item => item.ToString()).ToArray()));
                var list = this.LoadDataCallback(_rp);
                if (list != null && list?.Length > 0) {
                    ServiceBookingLst = new ObservableCollection<GetBookingLstResult>(list);
                    PageVM.RecordCount = list.FirstOrDefault()?.wRecordCount ?? 0;
                } else {
                    ServiceBookingLst = new ObservableCollection<GetBookingLstResult>();
                    PageVM.RecordCount = 0;
                }
            } catch (Exception ex) {
                ShowMessage(DialogType.Error, string.Format("{0} {1}", "Get Dept Request Room Lst", ex.Message));
            } finally {
                this.IsBusy = false;
                //----------测试---------
                ServiceBookingLst = new ObservableCollection<CRMDashboard.GetBookingLstResult>();
                ServiceBookingLst.Add(new GetBookingLstResult() { wAgentCodeIn = "1" });
                ServiceBookingLst.Add(new GetBookingLstResult() { wAgentCodeIn = "2" });
            }

        }

        private GetBookingLstRp LoadData(string[] filters) {
            string pFilterXML = $"<Filter {string.Join(" ", filters?.Where(filter => !string.IsNullOrWhiteSpace(filter)))} />";
            return null;
        }

        private GetBookingLstResult[] LoadDataCallback(GetBookingLstRp rp) {
            GetBookingLstResult[] list = null;
            if (rp != null) {
                if (rp.msg == "OK") {
                    if (rp.wLst?.Length > 0) {

                        list = rp.wLst;
                    }
                } else {
                    ShowMessage(DialogType.Information, Lang.global_msgNoRecord);
                }
            } else {
                ShowMessage(DialogType.Error, string.Format("{0} {1}", "Get Dept Request Room Lst", rp.msg));
            }
            return list;
        }

        private async Task LoadDropDownData() {
            try {
                ObservableCollection<Option> _currDateLst = null;
                ObservableCollection<Option> _typeLst = null;
                ObservableCollection<Option> _serviceCounterlst = null;

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _currDateLst = this.LoadCurrDateLst(),
                        () => _typeLst = this.LoadTypeLst(),
                        () => _serviceCounterlst = this.LoadServiceCounterLst());
                });

                this.LoadCurrDateLstCallback(_currDateLst);
                this.LoadTypeLstCallback(_typeLst);
                this.LoadServiceCounterLstCallback(_serviceCounterlst);
            } catch (Exception e) {
                ShowMessage(DialogType.Error, e.Message);
            }


        }

        private ObservableCollection<Option> LoadCurrDateLst() {
            var _lst = new ObservableCollection<Option>() { new Option { Key = " ", Title = Lang.txtAll } };
            _lst.Add(new Option { Title = Lang.wInputDate, Key = "wInputDate" });
            _lst.Add(new Option { Title = Lang.wDebitDate, Key = "wDebitDate" });
            return _lst;
        }

        private ObservableCollection<Option> LoadServiceCounterLst() {
            var _serviceCountList = new ObservableCollection<Option>() { new Option { Key = " ", Title = Lang.txtAll } };
            foreach (var item in SysInfo.mServiceCounter) {
                _serviceCountList.Add(new Option { Title = item.wCode.Trim() + " - " + item.wName.Trim(), Key = item.RowID.ToString() });
            }
            return _serviceCountList;
        }

        private void LoadCurrDateLstCallback(ObservableCollection<Option> currDatelst) {
            var _currDateLstFilter = this.FilterLst.First(item => item.Name == "CurDateTime");
            _currDateLstFilter.ItemLst = currDatelst;
            _currDateLstFilter.SelectedItem = currDatelst.FirstOrDefault();
        }

        private ObservableCollection<Option> LoadTypeLst() {
            var _lst = new ObservableCollection<Option>() { new Option { Key = " ", Title = Lang.txtAll } };
            foreach (var item in SysInfo.mCRMDBLookup.Where(item => item.wType == "MODULE")) {
                _lst.Add(new Option { Title = item.wCode.Trim() + " - " + item.wTitle.Trim(), Key = item.wCode.ToString() });
            }
            return _lst;
        }

        private void LoadTypeLstCallback(ObservableCollection<Option> typeLst) {
            var _typelst = this.FilterLst.First(item => item.Name == "TypeLst");
            _typelst.ItemLst = typeLst;
            _typelst.SelectedItem = typeLst.FirstOrDefault();

        }

        private void LoadServiceCounterLstCallback(ObservableCollection<Option> typeLst) {
            var _typelst = this.FilterLst.First(item => item.Name == "ServiceCounterLst");
            _typelst.ItemLst = typeLst;
            _typelst.SelectedItem = typeLst.FirstOrDefault();

        }

        private void InitialDefaultFilter() {
            this.FilterLst.Add(new FilterModel("CurDateTime", FilterType.ComboBox, 0) { Title = Lang.wCurDateTime, IsManual = false, StringFormat = "pCurDateTime=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("SelectStartDt", FilterType.Date, 1) { Title = Lang.txtDateTitle, IsManual = false, StringFormat = "pSelectStartDt=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("SelectEndDt", FilterType.Date, 2) { Title = Lang.txtDateTo, IsManual = false, StringFormat = "pSelectEndDt=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("TypeLst", FilterType.ComboBox, 3) { Title = Lang.txtType, IsManual = false, StringFormat = "pType=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("ServiceCounterLst", FilterType.ComboBox, 4) { Title = Lang.wDebitSerAccount, IsManual = false, StringFormat = "pServericeID=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("AgenCode", FilterType.TextBox, 5) { Title = Lang.txtAgentCodeInTitle, IsManual = false, StringFormat = "pAgenCode=\"{0}\"" });
        }


        public void FilterButton_Click(object sender, RoutedEventArgs e) {
            this.PageVM.PageNum = 1;
        }

        private void ConfirmData(object param) {

        }
    }

    public class GetBookingLstResult {
        public int wRecordCount;
        public string wAgentCodeIn { get; set; }
    }

    public class GetBookingLstRp {
        public string msg;
        public GetBookingLstResult[] wLst;
    }

    public class GetBookingLstRt {

    }

}
