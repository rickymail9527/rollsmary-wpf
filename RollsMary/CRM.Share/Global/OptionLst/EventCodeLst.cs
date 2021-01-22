using CRM.Share.Service;
using CRM.Share.ShareService;
using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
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
        public static GetEventCodeListResult[] GetEvenCodeLstResult(bool isIncludeTerminate = false) {
            if (__eventCodeLst?.Any() != true) {
                var _rp = Get();
                if (_rp?.msg == "OK" && _rp.wLst.Length > 0) {
                    __eventCodeLst = _rp.wLst;
                } else {
                    __eventCodeLst = null;
                }
            }

            GetEventCodeListResult[] _eventCodeLst = null;

            if (!isIncludeTerminate) {
                _eventCodeLst = __eventCodeLst.Where(item => item.wStatus == 'A')?.ToArray();
            } else {
                _eventCodeLst = __eventCodeLst;
            }

            return __eventCodeLst;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static ObservableCollection<Option> GetEvenCodeLst(bool isIncludeTerminate = false) {
            if (__eventCodeLst?.Any() != true) {
                var _rp = Get();
                if (_rp?.msg == "OK" && _rp.wLst.Length > 0) {
                    __eventCodeLst = _rp.wLst;
                } else {
                    __eventCodeLst = null;
                }
            }

            var _eventCodeLst = new ObservableCollection<Option>() { new Option { Title = string.Empty, Key = " " } };
            GetEventCodeListResult[] _lst = null;

            if (!isIncludeTerminate) {
                _lst = __eventCodeLst?.Where(item => item.wStatus == 'A')?.ToArray();
            } else {
                _lst = __eventCodeLst;
            }
            _eventCodeLst.AddRange(__eventCodeLst?.Select(result => new Option { Title = result.wEventCode + " - " + result.Name, Key = result.RowID.ToString() }));

            return _eventCodeLst;
        }

        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetEventCodeList_ShareRp Get() {
            if (__eventCodeRp == null) {
                var _rt = new GetEventCodeList_ShareRt() {
                    pStatus = null,
                    pLangCd = LoginInfo.wUsrSysLang,
                    bIp = LoginInfo.wCurrentIp
                };
                var _repository = new ShareRepository();
                __eventCodeRp = _repository.GetEventCodeList(_rt);
            }
            return __eventCodeRp;
        }
    }
}
