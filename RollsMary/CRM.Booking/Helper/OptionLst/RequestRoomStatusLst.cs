using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Media;

namespace CRM.Booking.Helper.OptionLst {
    public static class RequestRoomStatusLst {
        private static ObservableCollection<Option> __statusLst;

        public static ObservableCollection<Option> Get(bool pEmptyOption = false) {
            if (__statusLst?.Any() != true) {
                __statusLst = new ObservableCollection<Option>();
                __statusLst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "DEPTROOM_RESPONSE_STATUS").OrderBy(item => item.wSeqNo).Select(item => new Option { Key = item.wCode, Title = item.wTitle }));

                var _action = new Action<string, string>((key, color) => {
                    __statusLst.Where(item => item.Key == key).Foreach(item => item.Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(color)));
                });

                _action("NEW", "#FF4B8C00");  // 新增中
                _action("P", "#FFF5A623");    // 處理中
                _action("C", "#FF347BCC");    // 完成
                _action("RJ", "#FFD74153");   // 已拒絕
                _action("UQ", "#FFD74153");   // 不達標
                _action("CL", "#FFD74153");   // 取消
            }

            var _statusLst = new ObservableCollection<Option>();
            if (pEmptyOption)
                _statusLst.Add(new Option { Key = string.Empty, Title = string.Empty });

            // 因為狀態是有流程的，所以此處全部都設置IsEnabled=false
            _statusLst.AddRange(__statusLst.Select(item => new Option { Key = item.Key, Title = item.Title, Color = item.Color, IsEnabled = false }));

            return _statusLst;
        }
    }
}
