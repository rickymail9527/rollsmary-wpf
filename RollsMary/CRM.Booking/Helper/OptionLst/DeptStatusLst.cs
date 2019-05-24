using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Windows.Media;

namespace CRM.Booking.Helper.OptionLst {
    public static class DeptStatusLst {
        private static ObservableCollection<Option> __statusLst;

        public static ObservableCollection<Option> Get(bool pEmptyOption = false) {
            if (__statusLst?.Any() != true) {
                __statusLst = new ObservableCollection<Option>();
                __statusLst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "DEPTROOM_PROCESS_STATUS").OrderBy(item => item.wSeqNo).Select(item => new Option { Key = item.wCode, Title = item.wTitle, IsEnabled = item.wCanSelect == 'Y' }));

                var _action = new Action<string, string>((key, color) => {
                    __statusLst.Where(item => item.Key == key).Foreach(item => item.Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(color)));
                });

                _action("RA", "#FFF5A623");    // 需求申请 --> CL
                _action("CB", "#FFF5A623");    // 客人自訂 --> CL3
                _action("RQ", "#FFF5A623");    // 排隊 --> CB、CL
                _action("CL", "#FFD74153");    // 取消行程 --> 
                _action("CS_RQ", "#FFF5A623"); // CS排隊
                _action("CS_RU", "#FFF5A623"); // CS更正 --> CL2
                _action("CS_RA", "#FF4B8C00"); // CS直批 --> CL3
                _action("CS_RC", "#FF4B8C00"); // CS確認 --> CL2
                _action("CS_RJ", "#FFD74153"); // CS拒絕 --> CS_RJ
                _action("CS_ST", "#FF4B8C00"); // CS轉介太旅
                _action("CS_AH", "#FF4B8C00"); // 確認派房
                _action("CS_UQ", "#FFD74153"); // 不達標
                _action("CS_MM", "#FFD74153"); // 輸入錯誤
                _action("RC", "#FF4B8C00");    // 需要確認  --> CL3
                _action("RU", "#FFF5A623");    // 需要更正  --> CL2
                _action("CL2", "#FFD74153");   // 取消行程(2)
                _action("CL3", "#FFD74153");   // 取消行程(3)
                _action("TK", "#FF4B8C00");    // 已取匙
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
