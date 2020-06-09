using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System;
using System.Collections.ObjectModel;
using System.Linq;
using System.Runtime.CompilerServices;

namespace CRM.Share.Global.OptionLst {
    public static class TicketCollectionPointLst {
        private static GetTicketCollectionPoint_ShareRp __rp;

        [MethodImpl(MethodImplOptions.Synchronized)]
        // 清空緩存，重新Get db數據
        public static void Cleanup() {
            __rp = null;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        private static GetTicketCollectionPoint_ShareRp Get() {
            if (__rp == null) {
                var _rt = new GetTicketCollectionPoint_ShareRt() {
                    bIp = LoginInfo.wCurrentIp
                };

                var _rp = new ShareRepository().GetTicketCollectionPoint(_rt);

                __rp = _rp?.msg == "OK" && _rp.wLst?.Length > 0 ? _rp : null;
            }

            return __rp;
        }

        private static ObservableCollection<Option> GetTicketCollectionPoint(Func<GetTicketCollectionPoint_ShareResult, bool> predicate) {
            var _rp = Get();

            var _lst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = string.Empty, wDescr = string.Empty } };
            _lst.AddRange(_rp?.wLst?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.wCode, wDescr = item.wAddress, IsEnabled = item.wStatus == 'A' && predicate.Invoke(item) }));

            return _lst;
        }

        public static ObservableCollection<Option> GetAirTicketCollectionPointLst() {
            return GetTicketCollectionPoint(item => item.wIsAirTic == 'Y');
        }

        public static ObservableCollection<Option> GetVisaTicketCollectionPointLst() {
            return GetTicketCollectionPoint(item => item.wIsVisa == 'Y');
        }

        public static ObservableCollection<Option> GetCheckInTicketCollectionPointLst() {
            return GetTicketCollectionPoint(item => item.wIsCheckInService == 'Y');
        }

        public static ObservableCollection<Option> GetFerryTicketCollectionPointLst() {
            return GetTicketCollectionPoint(item => item.wIsFerryTic == 'Y');
        }

        public static ObservableCollection<Option> GetShowTicketCollectionPointLst() {
            return GetTicketCollectionPoint(item => item.wIsShowTic == 'Y');
        }
    }
}
