using CRM.Booking.BookingService;
using CRM.Booking.Model;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;

namespace CRM.Booking.ViewModel.DeptRequestRoom {
    public sealed class SunTripBookingHotelViewModel : DeptRoomBase {
        // Save Action Comes from RoomResponseViewModel
        private Func<RoomResponseModel, Task<bool>> SaveDeptRespRoom { get; }
        // Response
        public RoomResponseModel DeptRespRoomResult { get; }

        private Option __selectedBookingHotel;
        public Option SelectedBookingHotel {
            get { return __selectedBookingHotel; }
            set { this.SetValue(ref __selectedBookingHotel, value); }
        }

        public ReadOnlyCollection<Option> __bookingHotelLst;
        public ReadOnlyCollection<Option> BookingHotelLst {
            get { return __bookingHotelLst; }
            private set { this.SetValue(ref __bookingHotelLst, value); }
        }

        public SunTripBookingHotelViewModel(object pSaveDeptRespRoom, object pDeptRespRoom) {
            this.SaveDeptRespRoom = pSaveDeptRespRoom as Func<RoomResponseModel, Task<bool>>;
            this.DeptRespRoomResult = pDeptRespRoom as RoomResponseModel;
        }

        public async void OnLoaded(object sender, RoutedEventArgs e) {
            this.IsBusy = true;

            await this.LoadBookingHotelOfSunTrip();

            this.IsBusy = false;
        }

        public async void SaveButton_Click(object sender, RoutedEventArgs e) {
            if (this.SelectedBookingHotel == null) {
                ShowMessage(DialogType.Error, Lang.msgBookingHotelOfSunTrip);
                e.Handled = true;
            } else {
                if (this.DeptRespRoomResult?.RowId > 0) {
                    var _oldBookingRid = this.DeptRespRoomResult.HotelBookingRid;
                    this.DeptRespRoomResult.HotelBookingRid = this.SelectedBookingHotel.KeyID ?? 0;

                    this.IsBusy = true;
                    var _isValide = await this.SaveDeptRespRoom(this.DeptRespRoomResult);
                    this.IsBusy = false;

                    // Save完后要清空，否則如果保存失敗，退出不保存，在外面改其他狀態，會影響到結果
                    this.DeptRespRoomResult.HotelBookingRid = _oldBookingRid;

                    e.Handled = !_isValide;
                }
            }
        }

        public void SelectedBookingHotelChanged(string text) {
            if (this.SelectedBookingHotel == null) {
                this.SelectedBookingHotel = string.IsNullOrWhiteSpace(text) ? null : this.BookingHotelLst?.FirstOrDefault(item => item.Title == text);
            }
        }

        #region Load Data
        private async Task LoadBookingHotelOfSunTrip() {
            var _rp = default(GetBookingHotelOfSunTripRp);

            try {
                var _rt = new GetBookingHotelOfSunTripRt {
                    bIp = LoginInfo.wCurrentIp
                };

                _rp = await Task.Run(() => Repository.GetBookingHotelOfSunTrip(_rt));
            } catch (Exception e) {
                _rp = new GetBookingHotelOfSunTripRp { msg = e.Message };
            } finally {
                this.LoadBookingHotelOfSunTripCallback(_rp);
            }
        }

        private void LoadBookingHotelOfSunTripCallback(GetBookingHotelOfSunTripRp _rp) {
            if (_rp?.msg == "OK") {
                var _lst = new List<Option>();

                if (this.DeptRespRoomResult != null) {
                    _lst.Add(new Option { Key = this.DeptRespRoomResult.HotelBookingRid.ToString(), KeyID = this.DeptRespRoomResult.HotelBookingRid, Title = this.DeptRespRoomResult.HotelRefNo });
                }

                _lst.AddRange(_rp.wLst?.OrderByDescending(item => item.wRefNo).Select(item => new Option { Key = item.wBookingRid.ToString(), KeyID = item.wBookingRid, Title = item.wRefNo }));

                this.BookingHotelLst = new ReadOnlyCollection<Option>(_lst);

                this.SelectedBookingHotel = this.BookingHotelLst.FirstOrDefault();
            } else {
                if (_rp != null)
                    ShowMessage(DialogType.Error, _rp.msg);
            }
        }
        #endregion
    }
}
