using CRM.Booking.BookingService;
using CRM.Booking.Helper;
using CRM.Booking.Model;
using CRM.Booking.Service;
using CRM.Booking.ViewModel.DeptRequestRoom;
using GalaSoft.MvvmLight.Command;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Input;

namespace CRM.Booking.ViewModel.UserControls {
    public sealed class ServiceBookingLstViewModel : MvvmObserver {

        #region private properties

        private IBookingRepository __repositoty;
        private long __currRefID;

        #endregion

        #region property

        private PageNavigatorViewModel __pageVM;
        public PageNavigatorViewModel PageVM {
            get {
                if (__pageVM == null) {
                    __pageVM = new PageNavigatorViewModel { PageSize = 20 };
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
            set { this.SetValue(ref __selectedStartDt, value); }
        }

        private DateTime __selectedEndtDt = DateTime.Now.Date;
        public DateTime SelectedStartDate {
            get { return __selectedEndtDt; }
            set { this.SetValue(ref __selectedEndtDt, value); }
        }

        private ObservableCollection<FilterModel> __filterLst;
        public ObservableCollection<FilterModel> FilterLst {
            get { return __filterLst ?? (__filterLst = new ObservableCollection<FilterModel>()); }
        }

        private ObservableCollection<GetDeptRequestRoomLstResult> __serviceBookingLst;
        public ObservableCollection<GetDeptRequestRoomLstResult> ServiceBookingLst {
            get { return __serviceBookingLst; }
            set { Set(() => ServiceBookingLst, ref __serviceBookingLst, value); }
        }

        #endregion

        #region ICommand

        private ICommand __sortCommand;
        public ICommand SortCommand {
            get { return __sortCommand ?? (__sortCommand = new RelayCommand<object>(param => this.Sort(param))); }
        }

        private ICommand __confirmCommand;
        public ICommand ConfirmCommand {
            get { return __confirmCommand ?? (__confirmCommand = new RelayCommand<object>(param => this.ConfirmData(param))); }
        }

        #endregion

        public override void Set_ViewModel() {
            this.FunctionCd = ViewModelCode.SERVICEBOOKINGLST;
            base.Set_ViewModel();
        }

        public ServiceBookingLstViewModel() {
            this.__repositoty = new BookingRepository();
            this.InitialDefaultFilter();
        }

        public async void OnLoaded(long RefID) {
            this.IsBusy = true;

            __currRefID = RefID;
            await this.LoadDropDownData();
            PageVM.PageNum = 1;

            this.IsBusy = false;
        }

        private async void LoadData() {
            var _rp = await Task.Factory.StartNew(() => this.LoadData(this.FilterLst.Select(item => item.ToString()).ToArray()));
            var list = this.LoadDataCallback(_rp);
            if (list != null && list?.Length > 0) {
                ServiceBookingLst = new ObservableCollection<GetDeptRequestRoomLstResult>(list);
                PageVM.TotalRecord = list.FirstOrDefault()?.wRecordCount ?? 0;
            } else {
                ServiceBookingLst = new ObservableCollection<GetDeptRequestRoomLstResult>();
                PageVM.TotalRecord = 0;
            }
        }

        private GetDeptRequestRoomLstRp LoadData(string[] filters) {
            string pFilterXML1 = $"<Filter {string.Join(" ", filters?.Where(filter => !string.IsNullOrWhiteSpace(filter)))} />";
            string pFilterXML = $"<Filter pDeptCd =\"DEVELOP\" pCheckInDate=\"2018-02-01\" />";
            var _rt = new GetDeptRequestRoomLstRt {
                pFilterXML = pFilterXML,
                bPageNum = 1,
                bPageSize = 15,
                bIp = LoginInfo.wCurrentIp
            };

            return this.__repositoty.GetDeptRequestRoomLst(_rt);
        }

        private GetDeptRequestRoomLstResult[] LoadDataCallback(GetDeptRequestRoomLstRp rp) {
            GetDeptRequestRoomLstResult[] list = null;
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

                await Task.Factory.StartNew(() => {
                    Parallel.Invoke(
                        () => _currDateLst = this.LoadCurrDateLst(),
                        () => _typeLst = this.LoadTypeLst());
                });

                this.LoadCurrDateLstCallback(_currDateLst);
                this.LoadTypeLstCallback(_typeLst);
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

        private void LoadCurrDateLstCallback(ObservableCollection<Option> currDatelst) {
            var _currDateLstFilter = this.FilterLst.First(item => item.Name == "CurDateTime");
            _currDateLstFilter.ItemLst = currDatelst;
            _currDateLstFilter.SelectedItem = currDatelst.FirstOrDefault();
        }

        private ObservableCollection<Option> LoadTypeLst() {
            var _lst = new ObservableCollection<Option>() { new Option { Key = " ", Title = Lang.txtAll } };
            _lst.AddRange(Utils.GetLookupList("MODULE", false, false));
            return _lst;
        }

        private void LoadTypeLstCallback(ObservableCollection<Option> typeLst) {
            var _typelst = this.FilterLst.First(item => item.Name == "TypeLst");
            _typelst.ItemLst = typeLst;
            _typelst.SelectedItem = typeLst.FirstOrDefault();

        }

        private void InitialDefaultFilter() {
            this.FilterLst.Add(new FilterModel("CurDateTime", FilterType.ComboBox, 0) { Title = Lang.wCurDateTime, IsManual = false, StringFormat = "pCurDateTime=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("SelectStartDt", FilterType.Date, 1) { Title = Lang.txtDateTitle, IsManual = false, StringFormat = "pSelectStartDt=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("SelectEndDt", FilterType.Date, 2) { Title = Lang.txtDateTo, IsManual = false, StringFormat = "pSelectEndDt=\"{0}\"" });
            this.FilterLst.Add(new FilterModel("TypeLst", FilterType.ComboBox, 3) { Title = Lang.txtType, IsManual = false, StringFormat = "pType=\"{0}\"" });
        }

        private void Sort(object param) {
            if (param != null) {
                var propertyName = (string)param.GetType().GetProperty("PropertyName").GetValue(param);
                var direction = (ListSortDirection)param.GetType().GetProperty("Direction").GetValue(param);
                this.Sort(propertyName, direction);
            }
        }

        private void Sort(string propertyName, ListSortDirection direction) {
            GetDeptRequestRoomLstResult[] sortLst = null;
            if (!string.IsNullOrWhiteSpace(propertyName)) {
                if (direction == ListSortDirection.Ascending) {
                    sortLst = this.ServiceBookingLst?.OrderBy(item => item.GetType().GetProperty(propertyName).GetValue(item) as IComparable).ToArray();

                } else {
                    sortLst = this.ServiceBookingLst.OrderByDescending(item => item.GetType().GetProperty(propertyName).GetValue(item) as IComparable).ToArray();
                }
                this.ServiceBookingLst?.Clear();
                this.ServiceBookingLst?.AddRange(sortLst);
            }
        }

        public void FilterButton_Click(object sender, RoutedEventArgs e) {
            this.PageVM.PageNum = 1;
        }

        private void ConfirmData(object param) {

        }

    }
}
