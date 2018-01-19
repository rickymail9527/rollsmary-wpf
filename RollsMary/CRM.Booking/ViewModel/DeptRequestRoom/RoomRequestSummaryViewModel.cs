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
                    this.LoadHotelDataCallback(this.LoadHotelData(), this.__isInitial, true);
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
            set {
                if (this.SetValue(ref __selectedDate, value)) {
                    this.PageVM.PageNum = 1;
                }
            }
        }

        private Option __selectedHotel;
        public Option SelectedHotel {
            get { return __selectedHotel; }
            set {
                if (this.SetValue(ref __selectedHotel, value) && value != null) {
                    this.PageVM.PageNum = 1;
                }
            }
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
                    () => _roomReqSummaryRp = this.__isInitial ? null : this.LoadRoomRequestSummaryData(this.__deptCd, this.SelectedRegion?.Key, this.SelectedHotel?.KeyID, this.SelectedDate, this.PageVM.PageNum, this.PageVM.PageSize)
                ),
                () => {
                    var _isInitial = this.__isInitial;
                    this.__isInitial = false;

                    this.SetPage(_roomReqSummaryRp);
                    this.LoadHotelRoomDataCallback(_roomReqSummaryRp);
                    this.LoadHotelDataCallback(_hoteLst, _isInitial);
                    this.LoadRegionDataCallback(_regionLst, _isInitial);
                },
                e => { }
            );
        }

        private ObservableCollection<Option> LoadHotelData() {
            return BaseViewModel.GetHotelLst(this.SelectedRegion?.Key);
        }

        private void LoadHotelDataCallback(ObservableCollection<Option> hotelLst, bool isInitial, bool isUpdateByRegion = false) {
            if (isInitial || isUpdateByRegion)
                this.HotelLst = hotelLst;

            if (isUpdateByRegion)
                this.SelectedHotel = this.HotelLst?.FirstOrDefault();
        }

        private ObservableCollection<Option> LoadRegionData() {
            return BaseViewModel.GetRegionLst();
        }

        private void LoadRegionDataCallback(ObservableCollection<Option> regionLst, bool isInitial) {
            if (isInitial) {
                this.RegionLst = regionLst;
                this.SelectedRegion = RegionLst?.FirstOrDefault(item => item.Key == LoginInfo.wServiceCounterRegionCd);
            }
        }

        private GetRoomRequestSummaryLstRp LoadRoomRequestSummaryData(string pDeptCd, string pRegionCd, long? pHotelRid, DateTime pDate, int pPageNum, int pPageSize) {
            var _rt = new GetRoomRequestSummaryLstRt {
                pDeptCd = pDeptCd,
                pRegionCd = pRegionCd,
                pHotelRid = pHotelRid,
                pDate = pDate.Date,
                bPageNum = pPageNum > 0 ? pPageNum : 1,
                bPageSize = pPageSize > 0 ? pPageSize : 20,
                bIp = LoginInfo.wCurrentIp
            };

            return this.__repository.GetRoomRequestSummaryLst(_rt);
        }

        private void LoadHotelRoomDataCallback(GetRoomRequestSummaryLstRp rp) {
            this.RoomRequestSummaryLst.Clear();

            if (rp?.wLst?.Any() == true) {
                // 全部酒店
                var _allHotelLst = rp.wLst.Where(item => item.wHotelRid <= 0).ToList();

                var lst = rp.wLst.Where(item => item.wHotelRid > 0).GroupBy(item => new { item.wHotelRid, item.wHotelName }).Select(group => new RoomRequestSummaryModel {
                    Title = group.Key.wHotelName,
                    RoomRequestSummaryLst = new ObservableCollection<RoomRequestSummaryModel>(group.Where(item => item.wRoomRid > 0).Select(item => new RoomRequestSummaryModel {
                        Title = item.wRoomName,
                        RoomAllotmentAmt = item.wAllotmentQty ?? 0,
                        RoomRequestAmt = item.wRequestCount ?? 0,
                        RoomCompletedAmt = item.wCompleteCount ?? 0
                    }))
                }).ToList();

                // 把【全部酒店】Record放在第一行
                if (_allHotelLst.Count > 0) {
                    lst.Insert(0, new RoomRequestSummaryModel {
                        Title = _allHotelLst.First().wHotelName,
                        RoomAllotmentAmt = _allHotelLst.Sum(item => item.wAllotmentQty ?? 0),
                        RoomRequestAmt = _allHotelLst.Sum(item => item.wRequestCount ?? 0),
                        RoomCompletedAmt = _allHotelLst.Sum(item => item.wCompleteCount ?? 0)
                    });
                }

                this.RoomRequestSummaryLst.AddRange(lst);
                // 加載完數據，默認全部收起
                this.IsExpandedAll = false;
            }
        }

        private void SetPage(GetRoomRequestSummaryLstRp rp) {
            if (rp?.wLst?.Length > 0) {
                this.PageVM.TotalRecord = rp.wLst.First().wRecordCount ?? 0;
            } else {
                this.PageVM.TotalRecord = 0;
                this.PageVM.PageNum = 0;
            }
        }
    }
}