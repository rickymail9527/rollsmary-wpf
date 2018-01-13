using CRM.Booking.BookingService;
using CRM.Booking.Helper;
using CRM.Booking.Model;
using CRM.Booking.Service;
using Microstar.Navigator.MvvmSharp;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public class RoomRequestSummaryViewModel : MvvmObserver {
        private string __deptCd;
        private bool __isInitial = true;
        private BackgroundWorker __bgWorker;
        private IBookingRepository __repository;

        private PageNavigatorViewModel __pageVM;
        public PageNavigatorViewModel PageVM {
            get {
                if (__pageVM == null) {
                    __pageVM = new PageNavigatorViewModel();
                    __pageVM.PropertyChanged += (sender, e) => {
                        switch (e.PropertyName) {
                            case nameof(__pageVM.PageNum):
                                break;
                            default:
                                break;
                        }
                    };

                }
                return __pageVM;
            }
        }

        private bool __isExpandedAll;
        public bool IsExpandedAll {
            get { return __isExpandedAll; }
            set {
                if (this.SetValue(ref __isExpandedAll, value)) {
                    // 有子項的才可以展開
                    this.RoomRequestSummaryLst.Foreach(item => item.IsExpanded = value);
                }
            }
        }

        private ObservableCollection<Option> __regionLst;
        public ObservableCollection<Option> RegionLst {
            get { return __regionLst; }
            private set { this.SetValue(ref __regionLst, value); }
        }

        private Option __selectedRegion;
        public Option SelectedRegion {
            get { return __selectedRegion; }
            set {
                if (this.SetValue(ref __selectedRegion, value)) {
                    this.LoadHotelDataCallback(this.LoadHotelData());
                }
            }
        }


        private ObservableCollection<Option> __hotelLst;
        public ObservableCollection<Option> HotelLst {
            get { return __hotelLst; }
            private set { this.SetValue(ref __hotelLst, value); }
        }

        private DateTime __selectedDate = DateTime.Now.Date;
        public DateTime SelectedDate {
            get { return __selectedDate; }
            set { this.SetValue(ref __selectedDate, value); }
        }

        private Option __selectedHotel;
        public Option SelectedHotel {
            get { return __selectedHotel; }
            set { this.SetValue(ref __selectedHotel, value); }
        }

        private ObservableCollection<RoomRequestSummaryModel> __roomRequestSummaryLst;
        public ObservableCollection<RoomRequestSummaryModel> RoomRequestSummaryLst {
            get { return __roomRequestSummaryLst ?? (__roomRequestSummaryLst = new ObservableCollection<RoomRequestSummaryModel>()); }
            private set { this.SetValue(ref __roomRequestSummaryLst, value); }
        }

        public RoomRequestSummaryViewModel() {
            this.__repository = new BookingRepository();
        }

        #region Events
        public void OnLoaded(object sender, RoutedEventArgs e) {
            this.LoadData();
        }

        public void ExpandedButton_Checked(object sender, RoutedEventArgs e) {
            if (this.RoomRequestSummaryLst.All(item => item.RoomRequestSummaryLst.Count == 0 || item.IsExpanded))
                this.IsExpandedAll = true;
            else if (this.RoomRequestSummaryLst.All(item => item.RoomRequestSummaryLst.Count == 0 || !item.IsExpanded))
                this.IsExpandedAll = false;
        }
        #endregion

        public void SetRequestDepartment(string deptCd) {
            this.__deptCd = deptCd;
        }

        public void SetRequestDate(DateTime reqDate) {
            this.SelectedDate = reqDate.Date;
        }

        public void LoadData() {
            ObservableCollection<Option> _regionLst = null;
            ObservableCollection<Option> _hoteLst = null;
            GetRoomRequestSummaryLstRp _roomReqSummaryRp = null;

            this.__bgWorker?.CancelAsync();
            this.__bgWorker = BgWorker.DoWork(
                () => Parallel.Invoke(
                    () => _regionLst = this.__isInitial ? this.LoadRegionData() : null,
                    () => _hoteLst = this.__isInitial ? this.LoadHotelData() : null,
                    () => _roomReqSummaryRp = this.LoadRoomRequestSummaryData(this.__deptCd, this.SelectedDate, this.PageVM.PageNum, this.PageVM.PageSize)
                ),
                () => {
                    this.LoadHotelDataCallback(_hoteLst);
                    this.LoadRegionDataCallback(_regionLst);
                    this.LoadHotelRoomDataCallback(_roomReqSummaryRp, this.SelectedHotel?.KeyID <= 0);

                    this.__isInitial = false;
                },
                e => { }
            );
        }

        private ObservableCollection<Option> LoadHotelData() {
            return BaseViewModel.GetHotelLst(this.SelectedRegion?.Key);
        }

        private void LoadHotelDataCallback(ObservableCollection<Option> hotelLst) {
            this.HotelLst = hotelLst;
            this.SelectedHotel = this.HotelLst?.FirstOrDefault();
        }

        private ObservableCollection<Option> LoadRegionData() {
            return BaseViewModel.GetRegionLst();
        }

        private void LoadRegionDataCallback(ObservableCollection<Option> regionLst) {
            this.RegionLst = regionLst;
            if (__isInitial)
                SelectedRegion = RegionLst.Where(dl => dl.Key == LoginInfo.wServiceCounterRegionCd).FirstOrDefault();
        }

        private GetRoomRequestSummaryLstRp LoadRoomRequestSummaryData(string pDeptCd, DateTime pDate, int pPageNum, int pPageSize) {
            var _rt = new GetRoomRequestSummaryLstRt {
                bPageNum = pPageNum > 0 ? pPageNum : 1,
                bPageSize = pPageSize > 0 ? pPageSize : 20,
                pDeptCode = pDeptCd,
                pDate = pDate.Date,
                bIp = LoginInfo.wCurrentIp
            };

            return this.__repository.GetRoomRequestSummaryLst(_rt);
        }

        private void LoadHotelRoomDataCallback(GetRoomRequestSummaryLstRp rp, bool sumHotelRoomLst = true) {
            this.RoomRequestSummaryLst.Clear();

            if (rp?.wLst?.Any() == true) {
                var lst = rp.wLst.GroupBy(item => new { item.wHotelRid, item.wHotelName }).Select(group => new RoomRequestSummaryModel {
                    Title = group.Key.wHotelName,
                    //RoomAllotmentAmt = group.Sum(item => item.wAllotmentQty ?? 0),
                    //RoomRequestAmt = group.Sum(item => item.wRequestCount ?? 0),
                    //RoomCompletedAmt = group.Sum(item => item.wCompletedCount ?? 0),
                    RoomRequestSummaryLst = new ObservableCollection<RoomRequestSummaryModel>(group.Select(item => new RoomRequestSummaryModel {
                        Title = item.wRoomName,
                        RoomAllotmentAmt = item.wAllotmentQty ?? 0,
                        RoomRequestAmt = item.wRequestCount ?? 0,
                        RoomCompletedAmt = item.wCompletedCount ?? 0
                    }))
                }).ToList();


                this.RoomRequestSummaryLst.AddRange(lst);
            }
        }
    }
}
