using CRM.Booking.BookingService;
using CRM.Booking.Model;
using CRM.Booking.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.ComponentModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public class RoomRequestSummaryViewModel : DeptRoomBase {
        private bool __isInitial = true;
        // Summary權限，是否Load Summary數據
        private bool __isSummaryVisible;
        // 向哪個部門申請酒店房間
        private string __deptCd;
        // 人為選擇/系統自動選擇
        private bool __isSelectedManual = true;

        private BackgroundWorker __bgWorker;
        private readonly IBookingRepository __repository = new BookingRepository();

        #region PROPERTY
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

        private Option __selectedRegion;
        public Option SelectedRegion {
            get { return __selectedRegion; }
            set {
                // 當value不為空時，Raise Property Changed Event
                if (this.SetValue(ref __selectedRegion, value, value != null) && value != null && !this.__isInitial) {
                    this.SelectedRoomReqSummary = null;
                    this.LoadHotelData();
                }
            }
        }

        private ReadOnlyObservableCollection<Option> __regionLst;
        public ReadOnlyObservableCollection<Option> RegionLst {
            get { return __regionLst ?? (__regionLst = new ReadOnlyObservableCollection<Option>(new ObservableCollection<Option>())); }
            private set { this.SetValue(ref __regionLst, value); }
        }

        private Option __selectedHotel;
        public Option SelectedHotel {
            get { return __selectedHotel; }
            set {
                // 當value不為空時，Raise Property Changed Event
                if (this.SetValue(ref __selectedHotel, value, value != null) && value != null && !this.__isInitial) {
                    this.SelectedRoomReqSummary = null;
                    this.PageVM.PageNum = 1;
                }
            }
        }

        private ReadOnlyObservableCollection<Option> __hotelLst;
        public ReadOnlyObservableCollection<Option> HotelLst {
            get { return __hotelLst ?? (__hotelLst = new ReadOnlyObservableCollection<Option>(new ObservableCollection<Option>())); }
            private set { this.SetValue(ref __hotelLst, value); }
        }

        private Option __selectedHotelType;
        public Option SelectedHotelType {
            get { return __selectedHotelType; }
            set {
                // 當value不為空時，Raise Property Changed Event
                if (this.SetValue(ref __selectedHotelType, value, value != null) && value != null && !this.__isInitial) {
                    this.SelectedRoomReqSummary = null;
                    this.LoadHotelData();
                }
            }
        }

        private ReadOnlyObservableCollection<Option> __hotelTypeLst;
        public ReadOnlyObservableCollection<Option> HotelTypeLst {
            get { return __hotelTypeLst ?? (__hotelTypeLst = new ReadOnlyObservableCollection<Option>(new ObservableCollection<Option>())); }
            private set { this.SetValue(ref __hotelTypeLst, value); }
        }

        private DateTime __selectedDate = DateTime.Today;
        public DateTime SelectedDate {
            get { return __selectedDate; }
            set { this.SetValue(ref __selectedDate, value); }
        }

        private long __selectedEventRid;
        public long SelectedEventRid {
            get { return __selectedEventRid; }
            set { this.SetValue(ref __selectedEventRid, value); }
        }

        private RoomRequestSummaryModel __selectedRoomReqSummary;
        public RoomRequestSummaryModel SelectedRoomReqSummary {
            get { return __selectedRoomReqSummary; }
            set { this.SetValue(ref __selectedRoomReqSummary, value, this.__isSelectedManual); }
        }

        private ObservableCollection<RoomRequestSummaryModel> __roomRequestSummaryLst;
        public ObservableCollection<RoomRequestSummaryModel> RoomRequestSummaryLst {
            get { return __roomRequestSummaryLst ?? (__roomRequestSummaryLst = new ObservableCollection<RoomRequestSummaryModel>()); }
            private set { this.SetValue(ref __roomRequestSummaryLst, value); }
        }
        #endregion

        #region OVERRIDE
        public override void Cleanup() {
            this.RoomRequestSummaryLst = null;
            this.__bgWorker?.CancelAsync();

            base.Cleanup();
        }
        #endregion

        #region Events
        public void OnLoaded(object sender, RoutedEventArgs e) {
            // Load DropDown Lst
            this.LoadData();
        }

        // 子項展開/收起時，計算是否所有子項都展開/收起
        public void ExpandedButton_Checked(object sender, RoutedEventArgs e) {
            if (this.RoomRequestSummaryLst.All(item => item.RoomRequestSummaryLst.Count == 0 || item.IsExpanded))
                this.IsExpandedAll = true;
            else if (this.RoomRequestSummaryLst.All(item => item.RoomRequestSummaryLst.Count == 0 || !item.IsExpanded))
                this.IsExpandedAll = false;
        }

        public void SelectedHotelChanged(string text) {
            if (this.SelectedHotel == null) {
                var hotel = string.IsNullOrWhiteSpace(text) ? null : this.HotelLst.FirstOrDefault(item => $"{item.Key} - {item.Title}" == text || item.Title == text || item.Key == text);
                this.SelectedHotel = hotel ?? this.HotelLst.FirstOrDefault();
            }
        }

        public void SelectedRegionChanged(string text) {
            if (this.SelectedRegion == null) {
                var region = string.IsNullOrWhiteSpace(text) ? null : this.RegionLst.FirstOrDefault(item => $"{item.Key} - {item.Title}" == text || item.Title == text || item.Key == text);
                this.SelectedRegion = region ?? this.RegionLst.FirstOrDefault();
            }
        }
        #endregion

        public void SetRequestDepartment(string pDeptCd, bool pIsSummaryVisible) {
            this.__isSummaryVisible = pIsSummaryVisible;
            if (this.Set(ref __deptCd, pDeptCd, false) && !this.__isInitial)
                this.LoadHotelData();
        }

        public void SetRequestDate(DateTime pReqDate) {
            if (this.SelectedDate.Date != pReqDate.Date && !this.__isInitial) {
                this.SelectedDate = pReqDate.Date;
                this.LoadHotelData();
            }
        }

        // SignalR
        public void LoadData(DateTime[] dateLst) {
            Application.Current.Dispatcher.Invoke(() => {
                if (dateLst?.Length > 0) {
                    // 如果要更新的日期在當前Calendar中有顯示才Update
                    if (dateLst.Any(date => date.Date == this.SelectedDate.Date))
                        this.LoadData(false);
                }
            });
        }

        // OnLoaded初始化
        // 翻頁
        // SignalR
        // 整個界面刷新
        // 保存更新
        public void LoadData(bool pIsBusy = true) {
            this.IsBusy = pIsBusy;

            ObservableCollection<Option> _regionLst = null;
            ObservableCollection<Option> _hotelTypeLst = null;
            GetDeptRoomRequestSummaryLstRp _roomReqSummaryRp = null;

            var _filterLst = new Dictionary<string, string>() {
                { "pDeptCd", $"{this.__deptCd}"},
                { "pRegionCd", $"{this.SelectedRegion?.Key}"},
                { "pHotelType", $"{this.SelectedHotelType?.Key}"},
                { "pHotelRid", $"{this.SelectedHotel?.KeyID}"},
                { "pEventRid", $"{this.SelectedEventRid}"},
                { "pDate", $"{this.SelectedDate.ToString("yyyy-MM-dd")}"}
            };

            this.__bgWorker?.CancelAsync();
            this.__bgWorker = BgWorker.DoWork(
                () => Parallel.Invoke(
                    () => _regionLst = this.__isInitial ? this.LoadRegionData() : null,
                    () => _hotelTypeLst = this.__isInitial ? this.LoadHotelTypeData() : null,
                    // 如果是初始化或沒有權限，不Load Summary數據
                    () => _roomReqSummaryRp = (!this.__isInitial && this.__isSummaryVisible) ? this.LoadRoomRequestSummaryData(_filterLst, this.PageVM.PageNum, this.PageVM.PageSize) : null
                ),
                () => {
                    if (!this.__isInitial && this.__isSummaryVisible) {
                        this.LoadHotelRoomDataCallback(_roomReqSummaryRp);
                        this.SetPage(_roomReqSummaryRp);
                    }

                    // 第一次加載， Load一次Hotel list
                    if (this.__isInitial) {
                        this.LoadRegionDataCallback(_regionLst);
                        this.LoadHotelTypeDataCallback(_hotelTypeLst);

                        this.LoadHotelData(rp => {
                            this.__isInitial = false;
                            // 初始化，會Load一次HotelLst，Load完后默認選擇第一個酒店，選擇酒店會再去Load一下相關的Summary，
                            // 所以如果SelectedHotel不是Null時，不需要把IsBusy Set為False，當Load完Summary后會把IsBusy Set為False
                            if (this.SelectedHotel == null)
                                this.IsBusy = false;
                        });
                    } else {
                        this.IsBusy = false;
                    }
                },
                e => {
                    this.IsBusy = false;

                    ShowMessage(DialogType.Error, e.Message);
                }
            );
        }

        private ObservableCollection<Option> LoadRegionData() {
            return Helper.OptionLst.RegionLst.Get();
        }

        private void LoadRegionDataCallback(ObservableCollection<Option> regionLst) {
            if (regionLst != null) {
                this.RegionLst = new ReadOnlyObservableCollection<Option>(regionLst);
                this.SelectedRegion = this.RegionLst.FirstOrDefault();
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

        private void LoadHotelTypeDataCallback(ObservableCollection<Option> hotelTypeLst) {
            if (hotelTypeLst != null) {
                this.HotelTypeLst = new ReadOnlyObservableCollection<Option>(hotelTypeLst);
                this.SelectedHotelType = HotelTypeLst?.FirstOrDefault();
            }
        }

        // 獲取地區有/無房額的酒店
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
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };

            return this.__repository.GetDeptRoomRequestHotelLst(_rt);
        }

        private void LoadHotelDataCallback(GetDeptRoomRequestHotelLstRp rp) {
            if (rp?.msg != "OK")
                ShowMessage(DialogType.Error, rp?.msg);

            var hotelLst = new ObservableCollection<Option> { new Option { Key = string.Empty, KeyID = 0, Title = Lang.txtAllHotelRoomTitle } };
            if (rp?.wLst?.Length > 0) {
                hotelLst.AddRange(rp?.wLst?.Select(item => new Option { Key = item.wCode, KeyID = item.RowID, Title = item.wName }).OrderBy(item => item.Key).ThenBy(item => item.Title));
            }

            this.HotelLst = new ReadOnlyObservableCollection<Option>(hotelLst);
            this.SelectedHotel = this.HotelLst.FirstOrDefault();
        }

        private GetDeptRoomRequestSummaryLstRp LoadRoomRequestSummaryData(Dictionary<string, string> filterLst, int pPageNum, int pPageSize) {
            pPageNum = pPageNum > 0 ? pPageNum : 1;
            pPageSize = pPageSize > 0 ? pPageSize : 20;

            var _rt = new GetDeptRoomRequestSummaryLstRt {
                pTime = DateTime.UtcNow.ToString("yyyy-MM-dd HH:mm:ss"),
                pFilterXML = $"<Filter pPageNum=\"{pPageNum}\" pPageSize=\"{pPageSize}\" {string.Join(" ", filterLst.Where(item => !string.IsNullOrWhiteSpace(item.Value)).Select(item => $"{item.Key}=\"{item.Value}\""))} />",
                bPageNum = pPageNum,
                bPageSize = pPageSize,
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

            if (rp?.wLst?.Length > 0) {
                // 全部酒店
                var _allHotelLst = rp.wLst.Where(item => item.wHotelRid <= 0).ToList();

                var lst = rp.wLst.Where(item => item.wHotelRid > 0).GroupBy(item => new { item.wHotelRid, item.wHotelName }).Select(group => new RoomRequestSummaryModel {
                    HotelRid = group.Key.wHotelRid,
                    Title = group.Key.wHotelName,
                    HotelName = group.Key.wHotelName,
                    RequestQty = group.Sum(item => item.wRequestQty),
                    CompletedQty = group.Sum(item => item.wCompletedQty),
                    QueueQty = group.Sum(item => item.wQueueQty),
                    RoomRequestSummaryLst = new ObservableCollection<RoomRequestSummaryModel>(group.Where(item => item.wRoomRid > 0).Select(item => new RoomRequestSummaryModel {
                        HotelRid = group.Key.wHotelRid,
                        HotelName = group.Key.wHotelName,
                        RoomRid = item.wRoomRid,
                        RoomName = item.wRoomName,
                        Title = item.wRoomName,
                        AllotmentQty = item.wAllotmentQty,
                        RequestQty = item.wRequestQty,
                        CompletedQty = item.wCompletedQty,
                        QueueQty = item.wQueueQty
                    }))
                }).ToList();

                // 把【全部酒店】Record放在第一行
                if (_allHotelLst.Count > 0) {
                    lst.Insert(0, new RoomRequestSummaryModel {
                        HotelRid = 0,
                        Title = _allHotelLst.First().wHotelName,
                        HotelName = _allHotelLst.First().wHotelName,
                        AllotmentQty = _allHotelLst.Sum(item => item.wAllotmentQty),
                        RequestQty = _allHotelLst.Sum(item => item.wRequestQty),
                        CompletedQty = _allHotelLst.Sum(item => item.wCompletedQty),
                        QueueQty = _allHotelLst.Sum(item => item.wQueueQty)
                    });
                }

                this.RoomRequestSummaryLst = lst?.Count > 0 ? new ObservableCollection<RoomRequestSummaryModel>(lst) : new ObservableCollection<RoomRequestSummaryModel>();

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
                this.PageVM.TotalRecord = rp.wLst[0].wRecordCount;
            } else {
                this.PageVM.TotalRecord = 0;
                this.PageVM.PageNum = 0;
            }
        }
    }
}