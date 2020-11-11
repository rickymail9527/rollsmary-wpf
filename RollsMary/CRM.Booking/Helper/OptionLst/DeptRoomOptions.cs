using CRM.Booking.BookingService;
using CRM.Booking.Service;
using RollsMary.Share.Global;
using RollsMary.Share.Helper;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;
using System.Runtime.CompilerServices;
using System.Windows.Media;

namespace CRM.Booking.Helper.OptionLst {
    public static class DeptRoomOptions {
        private static GetDeptRoomOptionsRp _rp;

        // 線程同步，防止同時多次Call WCF
        [MethodImpl(MethodImplOptions.Synchronized)]
        public static GetDeptRoomOptionsRp Get(bool pReset = false) {
            if (_rp == null || pReset) {
                try {
                    var _rt = new GetDeptRoomOptionsRt {
                        pLangCd = LoginInfo.wUsrSysLang,
                        bIp = LoginInfo.wCurrentIp
                    };

                    var _repositoty = new BookingRepository();
                    _rp = _repositoty.GetDeptRoomOptions(_rt);
                } catch {

                } finally {
                    if (_rp?.msg != "OK") {
                        _rp = null;
                    }
                }
            }

            return _rp;
        }

        public static ReadOnlyCollection<Option> GetRequestDeptLst() {
            var _lst = new Collection<Option>();
            _lst.AddRange(SysInfo.mCRMDBLookup?.Where(item => item.wType == "DEPTREQROOM_DEPARMENT" && item.wStatus == 'A' && item.wCanSelect == 'Y').OrderBy(item => item.wSeqNo).Select(item => new Option { Key = item.wCode, Title = item.wTitle }));

            return new ReadOnlyCollection<Option>(_lst);
        }

        public static ReadOnlyCollection<Option> GetRegionLst(bool pIncludeEmptyOption) {
            var _rp = Get();

            var _lst = pIncludeEmptyOption ? new Collection<Option> { new Option { Key = string.Empty, Title = Lang.txtAllRegionTitle } } : new Collection<Option>();
            _lst.AddRange(_rp?.Options?.wRegionLst?.Where(item => item.wStatus == "A").Select(item => new Option { Key = item.wCode, Title = item.wTitle.Trim() }).OrderBy(item => item.Key).ThenBy(item => item.Title));

            return new ReadOnlyCollection<Option>(_lst);
        }

        public static ReadOnlyCollection<Option> GetEventTypeLst() {
            var _rp = Get();

            var _lst = new Collection<Option>();
            _lst.AddRange(_rp?.Options?.wEventTypeLst?.Where(item => item.wStatus == "A").OrderBy(item => item.wSeqNo).Select(item => new Option { Key = item.wCode, Title = item.wTitle }));

            return new ReadOnlyCollection<Option>(_lst);
        }

        public static ReadOnlyCollection<Option> GetDeptStatusLst(bool pIncludeEmptyOption) {
            var _rp = Get();

            // 因為狀態是有流程的，所以此處全部都設置IsEnabled=false
            var _lst = pIncludeEmptyOption ? new Collection<Option> { new Option { Key = string.Empty, Title = string.Empty } } : new Collection<Option>();
            _lst.AddRange(_rp?.Options?.wDeptStatusLst?.Where(item => item.wStatus == "A").OrderBy(item => item.wSeqNo).Select(item => new Option { Key = item.wCode, Title = item.wTitle, Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wColor)), IsEnabled = false }));

            return new ReadOnlyCollection<Option>(_lst);
        }

        public static ReadOnlyCollection<Option> GetRequestStatusLst(bool pIncludeEmptyOption) {
            var _rp = Get();

            // 因為狀態是有流程的，所以此處全部都設置IsEnabled=false
            var _lst = pIncludeEmptyOption ? new Collection<Option> { new Option { Key = string.Empty, Title = string.Empty } } : new Collection<Option>();
            _lst.AddRange(_rp?.Options?.wRequestStatusLst?.Where(item => item.wStatus == "A").OrderBy(item => item.wSeqNo).Select(item => new Option { Key = item.wCode, Title = item.wTitle, Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wColor)), IsEnabled = false }));

            return new ReadOnlyCollection<Option>(_lst);
        }

        public static ReadOnlyCollection<Option> GetHotelLst(string pRegionCd, bool pIncludeEmptyOption, bool pOnlyBaseHotel) {
            var _rp = Get();

            var _lst = pIncludeEmptyOption ? new Collection<Option> { new Option { Key = "ALL Hotel", KeyID = null, Title = Lang.txtAllHotelRoomTitle, IsEnabled = true } } : new Collection<Option>();
            _lst.AddRange(_rp?.Options?.wHotelLst?.Where(item => string.IsNullOrWhiteSpace(pRegionCd) || item.wRegion == pRegionCd).Select(item => new Option { Key = item.wCode, KeyID = item.RowID, Title = item.wName, IsEnabled = item.wStatus == "A" && (pOnlyBaseHotel == false || item.wIsBase == "1") }).OrderBy(item => item.Key).ThenBy(item => item.Title));

            return new ReadOnlyCollection<Option>(_lst);
        }

        public static ReadOnlyCollection<Option> GetHotelRoomLst(long? pHotelRID) {
            var _rp = Get();

            var _lst = new Collection<Option>();
            _lst.AddRange(_rp?.Options?.wHotelRoomLst?.Where(item => pHotelRID == null || item.wHotelRID == pHotelRID).Select(item => new Option { Key = item.wCode, KeyID = item.RowID, Title = item.wName, IsEnabled = item.wStatus == "A" }));

            return new ReadOnlyCollection<Option>(_lst);
        }

        public static ReadOnlyCollection<Event> GetEventLst() {
            var _rp = Get();

            var _lst = new Collection<Event>();
            _lst.AddRange(_rp?.Options?.wEventLst?.Where(item => item.wStatus == "A"));

            return new ReadOnlyCollection<Event>(_lst);
        }

        public static ReadOnlyCollection<Option> GetAccountTypeLst() {
            var _rp = Get();

            var _lst = new Collection<Option>();
            _lst.AddRange(_rp?.Options?.wAccountTypeLst?.Select(item => new Option { Key = item.wCode, Title = item.wTitle, Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wBackground)) }));

            return new ReadOnlyCollection<Option>(_lst);
        }

        public static ReadOnlyCollection<Option> GetAgentTypeLst() {
            var _rp = Get();

            var _lst = new Collection<Option>();
            _lst.AddRange(_rp?.Options?.wAgentTypeLst?.Select(item => new Option { Key = item.wCode, Title = item.wTitle, Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wBackground)) }));

            return new ReadOnlyCollection<Option>(_lst);
        }

        public static ReadOnlyCollection<Option> GetAgentIdentityTypeLst() {
            var _rp = Get();

            var _lst = new Collection<Option> { new Option() { Key = string.Empty, Title = string.Empty, wDescr = "#b9a46d" } };
            _lst.AddRange(_rp?.Options?.wAccountTypeLst?.Select(item => new Option { Key = item.wCode, Title = item.wTitle, Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wBackground)) }));

            return new ReadOnlyCollection<Option>(_lst);
        }

        public static ReadOnlyCollection<Option> GetAgentImportantLevelLst(bool pIncludeEmptyOption) {
            var _rp = Get();

            var _lst = pIncludeEmptyOption ? new Collection<Option> { new Option { Key = string.Empty, Title = string.Empty } } : new Collection<Option>();
            _lst.AddRange(_rp?.Options?.wAgentLevelLst?.Select(item => new Option { Key = item.wCode, Title = item.wTitle, Color = new SolidColorBrush((Color)ColorConverter.ConvertFromString(item.wBackground)) }));

            return new ReadOnlyCollection<Option>(_lst);
        }

        public static ReadOnlyCollection<Option> GetStaffLst(params string[] pDeptLst) {
            var _rp = Get();

            var _lst = new Collection<Option>();
            _rp?.Options?.wStaffLst?.Where(item => item.wCName == item.wEName).Foreach(item => item.wEName = string.Empty);
            _lst.AddRange(_rp?.Options?.wStaffLst?.Where(item => pDeptLst == null || pDeptLst.Length == 0 || pDeptLst.Any(deptCd => deptCd == item.wDept)).Select(item => new Option {
                Key = item.RowID.ToString(),
                KeyID = item.RowID,
                IsEnabled = item.wStatus == "ACTIVE",
                Title = $"{item.wCName}{(string.IsNullOrWhiteSpace(item.wCName) || string.IsNullOrWhiteSpace(item.wEName) ? string.Empty : " - ")}{item.wEName}",
                wDescr = $"{item.wCName}{(string.IsNullOrWhiteSpace(item.wCName) || string.IsNullOrWhiteSpace(item.wEName) ? string.Empty : "\n")}{item.wEName}",
            }).Where(item => !string.IsNullOrWhiteSpace(item.Title)).OrderBy(item => item.Title));

            return new ReadOnlyCollection<Option>(_lst);
        }

        public static string GetUsrDept(long pUsrRID) {
            return Get()?.Options?.wStaffLst?.FirstOrDefault(item => item.RowID == pUsrRID)?.wDept;
        }

        public static string GetUsrName(long pUsrRID) {
            return Get()?.Options?.wStaffLst?.FirstOrDefault(item => item.RowID == pUsrRID)?.wCName;
        }

        public static string GetUsrTel(long pUsrRID) {
            return Get()?.Options?.wStaffLst?.FirstOrDefault(item => item.RowID == pUsrRID)?.wPrivateTel;
        }
    }
}
