using CRM.Booking.BookingService;
using CRM.Booking.Model;
using CRM.Booking.Provider;
using CRM.Booking.Service;
using RollsMary.Base.ViewModel;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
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
        private bool __isSelectedManual = true;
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
                                // 首次加載時會加載兩次，第一次是加地區和酒店，第二次才是加載數據，不算重複調用（兩次Call的Api不一樣）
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

        private bool __canShowBusyCtrl = true;
        public bool CanShowBusyCtrl {
            get { return __canShowBusyCtrl; }
            set { this.SetValue(ref __canShowBusyCtrl, value); }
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
            private set {
                if (this.SetValue(ref __regionLst, value)) {
                    this.RegionProvider = new DeptRequestRoomOptionProvider(value);
                }
            }
        }

        private DeptRequestRoomOptionProvider __regionProvider;
        public DeptRequestRoomOptionProvider RegionProvider {
            get { return __regionProvider; }
            private set { this.SetValue(ref __regionProvider, value); }
        }

        private Option __selectedRegion;
        public Option SelectedRegion {
            get { return __selectedRegion; }
            set {
                if (this.SetValue(ref __selectedRegion, value) && value != null && !this.__isInitial) {
                    this.SelectedRoomReqSummary = null;
                    this.LoadHotelData();
                }
            }
        }

        private ObservableCollection<Option> __hotelLst;
        public ObservableCollection<Option> HotelLst {
            get { return __hotelLst; }
            private set {
                if (this.SetValue(ref __hotelLst, value)) {
                    this.HotelProvider = new DeptRequestRoomOptionProvider(value);
                }
            }
        }

        private DeptRequestRoomOptionProvider __hotelProvider;
        public DeptRequestRoomOptionProvider HotelProvider {
            get { return __hotelProvider; }
            private set { this.SetValue(ref __hotelProvider, value); }
        }

        private Option __selectedHotel;
        public Option SelectedHotel {
            get { return __selectedHotel; }
            set {
                if (this.SetValue(ref __selectedHotel, value, value != null) && value != null) {
                    this.SelectedRoomReqSummary = null;
                    this.PageVM.PageNum = 1;
                }
            }
        }

        private ObservableCollection<Option> __hotelTypeLst;
        public ObservableCollection<Option> HotelTypeLst {
            get { return __hotelTypeLst; }
            private set { this.SetValue(ref __hotelTypeLst, value); }
        }

        private Option __selectedHotelType;
        public Option SelectedHotelType {
            get { return __selectedHotelType; }
            set {
                if (this.SetValue(ref __selectedHotelType, value) && !this.__isInitial) {
                    this.SelectedRoomReqSummary = null;
                    this.LoadHotelData();
                }
            }
        }

        private DateTime __selectedDate = DateTime.Now.Date;
        public DateTime SelectedDate {
            get { return __selectedDate; }
            set { this.SetValue(ref __selectedDate, value); }
        }

        private long __oldSelectedEventRid;
        private long __selectedEventRid;
        public long SelectedEventRid {
            get { return __selectedEventRid; }
            private set { this.SetValue(ref __selectedEventRid, value); }
        }

        private ObservableCollection<RoomRequestSummaryModel> __roomRequestSummaryLst;
        public ObservableCollection<RoomRequestSummaryModel> RoomRequestSummaryLst {
            get { return __roomRequestSummaryLst ?? (__roomRequestSummaryLst = new ObservableCollection<RoomRequestSummaryModel>()); }
            private set { this.SetValue(ref __roomRequestSummaryLst, value); }
        }

        private RoomRequestSummaryModel __selectedRoomReqSummary;
        public RoomRequestSummaryModel SelectedRoomReqSummary {
            get { return __selectedRoomReqSummary; }
            set { this.SetValue(ref __selectedRoomReqSummary, value, this.__isSelectedManual); }
        }

        public RoomRequestSummaryViewModel() {
            this.__repository = new BookingRepository();
        }

        #region Events
        public void SelectedHotelChanged(string text) {
            if (this.SelectedHotel == null) {
                var hotel = string.IsNullOrWhiteSpace(text) ? null : this.HotelProvider?.ItemsSource?.FirstOrDefault(item => $"{item.Key} - {item.Title}" == text || item.Title == text || item.Key == text);
                this.SelectedHotel = hotel == null ? this.HotelProvider?.ItemsSource?.FirstOrDefault() : hotel;
            }
        }

        public void SelectedRegionChanged(string text) {
            if (this.SelectedRegion == null) {
                var region = string.IsNullOrWhiteSpace(text) ? null : this.RegionProvider?.ItemsSource?.FirstOrDefault(item => $"{item.Key} - {item.Title}" == text || item.Title == text || item.Key == text);
                this.SelectedRegion = region == null ? (this.RegionLst?.FirstOrDefault(item => item.Key == LoginInfo.wServiceCounterRegionCd) ?? this.RegionLst?.FirstOrDefault()) : region;
            }
        }

        public void RoomRequestSummaryLst_SelectedItemChanged(RoomRequestSummaryModel roomReqSum) {
            this.SelectedRoomReqSummary = roomReqSum;
        }

        public void OnLoaded(object sender, RoutedEventArgs e) {
            this.PageVM.PageNum = 1;
        }

        public void ExpandedButton_Checked(object sender, RoutedEventArgs e) {
            if (this.RoomRequestSummaryLst.All(item => item.RoomRequestSummaryLst.Count == 0 || item.IsExpanded))
                this.IsExpandedAll = true;
            else if (this.RoomRequestSummaryLst.All(item => item.RoomRequestSummaryLst.Count == 0 || !item.IsExpanded))
                this.IsExpandedAll = false;
        }
        #endregion

        public void SetRequestDepartment(string deptCd) {
            if (deptCd != this.__deptCd) {
                this.__deptCd = deptCd;
                if (!this.__isInitial) {
                    //this.PageVM.PageNum = 1;
                    this.LoadHotelData();
                }
            }
        }

        public void SetRequestDate(DateTime reqDate) {
            if (this.SelectedDate != reqDate || this.SelectedEventRid != this.__oldSelectedEventRid) {
                this.SelectedDate = reqDate.Date;
                this.__oldSelectedEventRid = this.SelectedEventRid;
                this.LoadHotelData();
            }
        }

        public void SetEvent(long pEventRid) {
            this.SelectedEventRid = pEventRid;
        }

        public void LoadData(DateTime[] dateLst) {
            if (dateLst?.Length > 0) {
                // 如果要更新的日期在當前Calendar中有顯示才Update
                if (dateLst.Any(date => date.Date == this.SelectedDate.Date)) {
                    Application.Current.Dispatcher.BeginInvoke(new Action(() => this.LoadData(false)));
                }
            }
        }

        public void LoadData(bool IsBusy = true) {
            ObservableCollection<Option> _regionLst = null;
            ObservableCollection<Option> _hotelTypeLst = null;
            GetDeptRoomRequestSummaryLstRp _roomReqSummaryRp = null;

            this.IsBusy = IsBusy;
            this.RoomRequestSummaryLst.Foreach(item => item = null);
            this.__bgWorker?.CancelAsync();
            this.__bgWorker = BgWorker.DoWork(
                () => Parallel.Invoke(
                    () => _regionLst = this.__isInitial ? this.LoadRegionData() : null,
                    () => _hotelTypeLst = this.__isInitial ? this.LoadHotelTypeData() : null,
                    () => _roomReqSummaryRp = this.__isInitial ? null : this.LoadRoomRequestSummaryData(this.__deptCd, this.SelectedRegion?.Key, this.SelectedHotelType?.Key, this.SelectedHotel?.KeyID, this.SelectedEventRid, this.SelectedDate, this.PageVM.PageNum, this.PageVM.PageSize)
                ),
                () => {
                    this.SetPage(_roomReqSummaryRp);
                    this.LoadHotelRoomDataCallback(_roomReqSummaryRp);
                    this.LoadHotelTypeDataCallback(_hotelTypeLst, this.__isInitial);
                    this.LoadRegionDataCallback(_regionLst, this.__isInitial);

                    if (!this.__isInitial)
                        this.IsBusy = false;

                    // 第一次加載， Load一次Hotel list
                    if (this.__isInitial) {
                        this.LoadHotelData(rp => {
                            this.__isInitial = false;
                            if (this.SelectedHotel == null)
                                this.IsBusy = false;
                        });
                    }
                },
                e => {
                    this.IsBusy = false;

                    ShowMessage(DialogType.Error, e.Message);
                }
            );
        }

        private void LoadHotelData(Action<GetDeptRoomRequestHotelLstRp> callback = null) {
            this.IsBusy = true;

            GetDeptRoomRequestHotelLstRp _rp = null;
            BgWorker.DoWork(
                () => _rp = this.LoadHotelData(this.__deptCd, this.SelectedRegion?.Key, this.SelectedHotelType?.Key, this.SelectedDate),
                () => {
                    callback?.Invoke(_rp);
                    this.LoadHotelDataCallback(_rp);
                },
                e => {
                    this.IsBusy = false;

                    ShowMessage(DialogType.Error, e.Message);
                }
            );
        }

        private GetDeptRoomRequestHotelLstRp LoadHotelData(string pDeptCd, string pRegionCd, string pHotelType, DateTime pDate) {
            var _rt = new GetDeptRoomRequestHotelLstRt {
                pDeptCd = pDeptCd,
                pRegionCd = pRegionCd,
                pHotelType = pHotelType,
                pDate = pDate,
                pStatus = 'A',
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return this.__repository.GetDeptRoomRequestHotelLst(_rt);
        }

        private void LoadHotelDataCallback(GetDeptRoomRequestHotelLstRp hotelLstRp) {
            if (hotelLstRp?.msg != "OK")
                ShowMessage(DialogType.Error, hotelLstRp?.msg);

            var hotelLst = new ObservableCollection<Option> { new Option { Key = string.Empty, KeyID = 0, Title = Lang.txtAllHotelRoomTitle } };
            if (hotelLstRp?.wLst?.Length > 0) {
                hotelLst.AddRange(hotelLstRp?.wLst?.Select(item => new Option { Key = item.wCode, KeyID = item.RowID, Title = item.wName }).OrderBy(item => item.Key).ThenBy(item => item.Title));
            }

            this.HotelLst = hotelLst;
            this.SelectedHotel = this.HotelLst?.FirstOrDefault();
        }

        private ObservableCollection<Option> LoadRegionData() {
            return Helper.OptionLst.RegionLst.Get();
        }

        private void LoadRegionDataCallback(ObservableCollection<Option> regionLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.RegionLst = regionLst;
                //this.SelectedRegion = this.RegionLst?.FirstOrDefault(item => item.Key == LoginInfo.wServiceCounterRegionCd) ?? this.RegionLst?.FirstOrDefault();
                this.SelectedRegion = this.RegionLst?.FirstOrDefault();
            }
        }

        private ObservableCollection<Option> LoadHotelTypeData() {
            return new ObservableCollection<Option> {
                new Option { Key = string.Empty, Title = Lang.txtAllHotelRoomTitle },
                new Option { Key = "HA", Title = Lang.txtHasAllotmentTitle },
                new Option { Key = "NA", Title = Lang.txtNoAllotmentTitle },
                new Option { Key = "LH", Title = Lang.txtLocalHotelTitle },
                new Option { Key = "EH", Title = Lang.txtExternalHotelTitle }
            };
        }

        private void LoadHotelTypeDataCallback(ObservableCollection<Option> hotelTypeLst, bool shouldUpdateLst = false) {
            if (shouldUpdateLst) {
                this.HotelTypeLst = hotelTypeLst;
                this.SelectedHotelType = HotelTypeLst?.FirstOrDefault();
            }
        }

        private GetDeptRoomRequestSummaryLstRp LoadRoomRequestSummaryData(string pDeptCd, string pRegionCd, string pHotelType, long? pHotelRid, long? pEventRid, DateTime pDate, int pPageNum, int pPageSize) {
            var _filterParams = string.Empty;
            _filterParams += string.IsNullOrWhiteSpace(pDeptCd) ? string.Empty : $"pDeptCd=\"{pDeptCd}\" ";
            _filterParams += string.IsNullOrWhiteSpace(pRegionCd) ? string.Empty : $"pRegionCd=\"{pRegionCd}\" ";
            _filterParams += string.IsNullOrWhiteSpace(pHotelType) ? string.Empty : $"pHotelType=\"{pHotelType}\" ";
            _filterParams += pHotelRid.GetValueOrDefault(0) <= 0 ? string.Empty : $"pHotelRid=\"{pHotelRid}\" ";
            _filterParams += pEventRid.GetValueOrDefault(0) <= 0 ? string.Empty : $"pEventRid=\"{pEventRid}\" ";
            _filterParams += $"pDate=\"{pDate.ToString("yyyy-MM-dd")}\" ";

            var _rt = new GetDeptRoomRequestSummaryLstRt {
                pFilterXML = $"<Filter {_filterParams} />",
                bPageNum = pPageNum > 0 ? pPageNum : 1,
                bPageSize = pPageSize > 0 ? pPageSize : 20,
                bLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return this.__repository.GetDeptRoomRequestSummaryLst(_rt);
        }

        private void LoadHotelRoomDataCallback(GetDeptRoomRequestSummaryLstRp rp) {
            this.__isSelectedManual = false;
            // 臨時緩存，Clear會清空
            var _selectedRoomReqSummary = this.SelectedRoomReqSummary;

            this.RoomRequestSummaryLst.Clear();

            if (rp?.wLst?.Any() == true) {
                // 全部酒店
                var _allHotelLst = rp.wLst.Where(item => item.wHotelRid <= 0).ToList();

                var lst = rp.wLst.Where(item => item.wHotelRid > 0).GroupBy(item => new { item.wHotelRid, item.wHotelName }).Select(group => new RoomRequestSummaryModel {
                    HotelRid = group.Key.wHotelRid,
                    Title = group.Key.wHotelName,
                    HotelName = group.Key.wHotelName,
                    RoomRequestAmt = group.Sum(item => item.wRequestCount.GetValueOrDefault(0)),
                    RoomCompletedAmt = group.Sum(item => item.wCompleteCount.GetValueOrDefault(0)),
                    RoomRequestSummaryLst = new ObservableCollection<RoomRequestSummaryModel>(group.Where(item => item.wRoomRid > 0).Select(item => new RoomRequestSummaryModel {
                        HotelRid = group.Key.wHotelRid,
                        HotelName = group.Key.wHotelName,
                        RoomRid = item.wRoomRid,
                        RoomName = item.wRoomName,
                        Title = item.wRoomName,
                        RoomAllotmentAmt = item.wAllotmentQty ?? 0,
                        RoomRequestAmt = item.wRequestCount ?? 0,
                        RoomCompletedAmt = item.wCompleteCount ?? 0
                    }))
                }).ToList();

                // 把【全部酒店】Record放在第一行
                if (_allHotelLst.Count > 0) {
                    lst.Insert(0, new RoomRequestSummaryModel {
                        HotelRid = 0,
                        Title = _allHotelLst.First().wHotelName,
                        HotelName = _allHotelLst.First().wHotelName,
                        RoomAllotmentAmt = _allHotelLst.Sum(item => item.wAllotmentQty ?? 0),
                        RoomRequestAmt = _allHotelLst.Sum(item => item.wRequestCount ?? 0),
                        RoomCompletedAmt = _allHotelLst.Sum(item => item.wCompleteCount ?? 0)
                    });
                }

                this.RoomRequestSummaryLst.AddRange(lst);

                if (_selectedRoomReqSummary != null) {
                    var selectedItem = this.RoomRequestSummaryLst.FirstOrDefault(item => item.HotelRid == _selectedRoomReqSummary.HotelRid);
                    if (selectedItem != null) {
                        if (_selectedRoomReqSummary.RoomRid > 0) {
                            var subSelectedItem = selectedItem.RoomRequestSummaryLst?.FirstOrDefault(item => item.RoomRid == _selectedRoomReqSummary.RoomRid);
                            if (subSelectedItem != null) {
                                subSelectedItem.IsSelected = true;
                                selectedItem.IsExpanded = true;
                            } else {
                                _selectedRoomReqSummary = null;
                            }
                        } else {
                            selectedItem.IsSelected = true;
                        }
                    } else {
                        _selectedRoomReqSummary = null;
                    }
                }

                // 加載完數據，默認全部收起
                this.IsExpandedAll = false;
            }

            this.__isSelectedManual = true;
        }

        private void SetPage(GetDeptRoomRequestSummaryLstRp rp) {
            if (rp?.wLst?.Length > 0) {
                this.PageVM.TotalRecord = rp.wLst.First().wRecordCount ?? 0;
            } else {
                this.PageVM.TotalRecord = 0;
                this.PageVM.PageNum = 0;
            }
        }
    }
}