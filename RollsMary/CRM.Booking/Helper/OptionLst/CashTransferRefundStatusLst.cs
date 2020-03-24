using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Media;

namespace CRM.Booking.Helper.OptionLst {
    public static class CashTransferRefundStatusLst {
        private static ObservableCollection<Option> __statusLst;

        public static ObservableCollection<Option> Get(bool pEmptyOption = false) {
            if (__statusLst?.Any() != true) {
                __statusLst = new ObservableCollection<Option>();
                __statusLst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "CASH_TRANSFER_REFUND_STATUS").OrderBy(item => item.wSeqNo).Select(item => new Option { Key = item.wCode, Title = item.wTitle }));

                var _action = new Action<string, string>((key, color) => {
                    __statusLst.Where(item => item.Key == key).Foreach(item => item.Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(color)));
                });

                _action("P", "#E59393");  // 待處理
                _action("A", "#FFCF61");    // 處理中
                _action("C", "#55B85D");    // 已完成
                _action("T", "#9B9B9B");   // 已取消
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
