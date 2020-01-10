using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using System.Collections.ObjectModel;
using System.Linq;
using System.Runtime.CompilerServices;

namespace CRM.Share.Global.OptionLst {
    public static class TicketCollectionPointLst {
        private static GetTicketCollectionPoint_ShareRp __ticketCollectionPointRp;
        private static GetTicketCollectionPointResult[] __ticketCollectionPointLst = null;

        [MethodImpl(MethodImplOptions.Synchronized)]
        // 清空緩存，重新Get db數據
        public static void ClearTicketCollectionPointLst() {
            __ticketCollectionPointLst = null;
            __ticketCollectionPointRp = null;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetTicketCollectionPoint_ShareRp GetTicketCollectionPointLst() {
            if (__ticketCollectionPointRp == null) {
                var _rt = new GetTicketCollectionPoint_ShareRt() {
                    pStatus = ' ',
                    bLangCd = LoginInfo.wUsrSysLang,
                    pwCode = string.Empty,
                    pName = string.Empty,
                    bPageNum = 1,
                    bPageSize = int.MaxValue,
                    bIp = LoginInfo.wCurrentIp
                };
                var _shareRepository = new ShareRepository();
                __ticketCollectionPointRp = _shareRepository.GetTicketCollectionPoint(_rt);
            }

            return __ticketCollectionPointRp;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetAllTicketCollectionPointLst() {
            var _ticketCollectionPointLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = string.Empty, wDescr = string.Empty } };

            if (__ticketCollectionPointLst?.Any() != true) {
                var _rp = GetTicketCollectionPointLst();
                if (_rp?.msg == "OK" && _rp.wLst.Length > 0) {
                    __ticketCollectionPointLst = _rp.wLst;
                } else {
                    __ticketCollectionPointLst = null;
                }
            }

            _ticketCollectionPointLst.AddRange(__ticketCollectionPointLst.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.wCode, wDescr = item.wAddress }));
            return _ticketCollectionPointLst;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetAirTicketCollectionPointLst(bool isIncludeTerminate = false) {
            if (__ticketCollectionPointLst?.Any() != true) {
                var _rp = GetTicketCollectionPointLst();
                if (_rp?.msg == "OK" && _rp.wLst.Length > 0) {
                    __ticketCollectionPointLst = _rp.wLst;
                } else {
                    __ticketCollectionPointLst = null;
                }
            }

            var _ticketCollectionPointLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = string.Empty, wDescr = string.Empty } };
            GetTicketCollectionPointResult[] _lst = null;

            if (__ticketCollectionPointLst?.Any() == true) {
                if (!isIncludeTerminate) {
                    _lst = __ticketCollectionPointLst.Where(item => item.wHasAirTic == 'Y' && item.wStatus == 'A')?.ToArray();
                } else {
                    _lst = __ticketCollectionPointLst.Where(item => item.wHasAirTic == 'Y')?.ToArray();
                }

                _ticketCollectionPointLst.AddRange(_lst?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.wCode, wDescr = item.wAddress }));
            }

            return _ticketCollectionPointLst;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetVisaTicketCollectionPointLst(bool isIncludeTerminate = false) {
            if (__ticketCollectionPointLst?.Any() != true) {
                var _rp = GetTicketCollectionPointLst();
                if (_rp?.msg == "OK" && _rp.wLst.Length > 0) {
                    __ticketCollectionPointLst = _rp.wLst;
                } else {
                    __ticketCollectionPointLst = null;
                }
            }

            var _ticketCollectionPointLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = string.Empty, wDescr = string.Empty } };
            GetTicketCollectionPointResult[] _lst = null;

            if (__ticketCollectionPointLst?.Any() == true) {
                if (!isIncludeTerminate) {
                    _lst = __ticketCollectionPointLst.Where(item => item.wHasVisa == 'Y' && item.wStatus == 'A')?.ToArray();
                } else {
                    _lst = __ticketCollectionPointLst.Where(item => item.wHasVisa == 'Y')?.ToArray();
                }

                _ticketCollectionPointLst.AddRange(_lst?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.wCode, wDescr = item.wAddress }));
            }

            return _ticketCollectionPointLst;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetCheckInTicketCollectionPointLst(bool isIncludeTerminate = false) {
            if (__ticketCollectionPointLst?.Any() != true) {
                var _rp = GetTicketCollectionPointLst();
                if (_rp?.msg == "OK" && _rp.wLst.Length > 0) {
                    __ticketCollectionPointLst = _rp.wLst;
                } else {
                    __ticketCollectionPointLst = null;
                }
            }

            var _ticketCollectionPointLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = string.Empty, wDescr = string.Empty } };
            GetTicketCollectionPointResult[] _lst = null;

            if (__ticketCollectionPointLst?.Any() == true) {
                if (!isIncludeTerminate) {
                    _lst = __ticketCollectionPointLst.Where(item => item.wHasCheckInService == 'Y' && item.wStatus == 'A')?.ToArray();
                } else {
                    _lst = __ticketCollectionPointLst.Where(item => item.wHasCheckInService == 'Y')?.ToArray();
                }
                _ticketCollectionPointLst.AddRange(_lst?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.wCode, wDescr = item.wAddress }));

            }

            return _ticketCollectionPointLst;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetFerryTicketCollectionPointLst(bool isIncludeTerminate = false) {
            if (__ticketCollectionPointLst?.Any() != true) {
                var _rp = GetTicketCollectionPointLst();
                if (_rp?.msg == "OK" && _rp.wLst.Length > 0) {
                    __ticketCollectionPointLst = _rp.wLst;
                } else {
                    __ticketCollectionPointLst = null;
                }
            }

            var _ticketCollectionPointLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = string.Empty, wDescr = string.Empty } };
            GetTicketCollectionPointResult[] _lst = null;

            if (__ticketCollectionPointLst?.Any() == true) {
                if (!isIncludeTerminate) {
                    _lst = __ticketCollectionPointLst.Where(item => item.wHasFerryTic == 'Y' && item.wStatus == 'A')?.ToArray();
                } else {
                    _lst = __ticketCollectionPointLst.Where(item => item.wHasFerryTic == 'Y')?.ToArray();
                }
                _ticketCollectionPointLst.AddRange(_lst?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.wCode, wDescr = item.wAddress }));

            }

            return _ticketCollectionPointLst;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetShowTicketCollectionPointLst(bool isIncludeTerminate = false) {
            if (__ticketCollectionPointLst?.Any() != true) {
                var _rp = GetTicketCollectionPointLst();
                if (_rp?.msg == "OK" && _rp.wLst.Length > 0) {
                    __ticketCollectionPointLst = _rp.wLst;
                } else {
                    __ticketCollectionPointLst = null;
                }
            }

            var _ticketCollectionPointLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = string.Empty, wDescr = string.Empty } };
            GetTicketCollectionPointResult[] _lst = null;

            if (__ticketCollectionPointLst?.Any() == true) {
                if (!isIncludeTerminate) {
                    _lst = __ticketCollectionPointLst.Where(item => item.wHasShowTic == 'Y' && item.wStatus == 'A')?.ToArray();
                } else {
                    _lst = __ticketCollectionPointLst.Where(item => item.wHasShowTic == 'Y')?.ToArray();
                }

                _ticketCollectionPointLst.AddRange(_lst?.Select(item => new Option { Title = item.wCode + " - " + item.wName, Key = item.wCode, wDescr = item.wAddress }));
            }

            return _ticketCollectionPointLst;
        }

    }
}
