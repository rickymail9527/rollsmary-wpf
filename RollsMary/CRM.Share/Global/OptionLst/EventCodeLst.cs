using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Share.Global;
using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
using System.Runtime.CompilerServices;

namespace CRM.Share.Global.OptionLst {
    public static class EventCodeLst {
        private static GetEventCodeListResult[] __eventCodeLst = null;
        private static GetEventCodeList_ShareRp __eventCodeRp = null;

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static void ClearEventCodeLst() {
            __eventCodeLst = null;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetEventCodeListResult[] GetEvenCodeLstResult(string pStatus) {
            if (__eventCodeLst?.Any() != true) {
                var _rp = Get();
                if (_rp?.msg == "OK" && _rp.wLst.Length > 0) {
                    __eventCodeLst = _rp.wLst;
                } else {
                    __eventCodeLst = null;
                }
            }

            GetEventCodeListResult[] _eventCodeLst = null;

            if (pStatus == "A") {
                _eventCodeLst = __eventCodeLst.Where(item => item.wStatus == 'A').ToArray();
            } else {
                _eventCodeLst = __eventCodeLst;
            }

            return __eventCodeLst;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetEvenCodeLst(string pStatus) {
            if (__eventCodeLst?.Any() != true) {
                var _rp = Get();
                if (_rp?.msg == "OK" && _rp.wLst.Length > 0) {
                    __eventCodeLst = _rp.wLst;
                } else {
                    __eventCodeLst = null;
                }
            }

            var _eventCodeLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = " " } };
            if (pStatus == "A") {
                _eventCodeLst.AddRange(__eventCodeLst?.Where(item => item.wStatus == 'A').Select(result => new Option { Title = result.wEventCode + " - " + result.Name, Key = result.RowID.ToString() }));
            } else {
                _eventCodeLst.AddRange(__eventCodeLst?.Select(result => new Option { Title = result.wEventCode + " - " + result.Name, Key = result.RowID.ToString() }));
            }
            return _eventCodeLst;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static List<Option> GetEvenCodeAllLst() {
            if (__eventCodeLst?.Any() != true) {
                var _rp = Get();
                if (_rp?.msg == "OK" && _rp.wLst.Length > 0) {
                    __eventCodeLst = _rp.wLst;
                } else {
                    __eventCodeLst = null;
                }
            }

            var _eventCodeLst = new List<Option>() { new Option { Title = string.Empty, Key = " " } };
            _eventCodeLst.AddRange(__eventCodeLst?.Select(result => new Option { Title = result.wEventCode + " - " + result.Name, Key = result.RowID.ToString() }));

            return _eventCodeLst;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetEventCodeList_ShareRp Get() {
            var _rt = new GetEventCodeList_ShareRt() {
                pStatus = null,
                pLangCd = LoginInfo.wUsrSysLang,
                bIp = LoginInfo.wCurrentIp
            };
            var _repository = new ShareRepository();
            __eventCodeRp = _repository.GetEventCodeList(_rt);
            return __eventCodeRp;
        }
    }
}
