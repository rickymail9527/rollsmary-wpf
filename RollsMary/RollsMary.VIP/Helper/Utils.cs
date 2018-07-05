using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;
using System.Linq;

namespace RollsMary.VIP.Helper {
    public static class Utils {
        public static ObservableCollection<Option> GetCRMLookup(string pType, bool pEmptyOption = true, bool pShowCodeTitle = true) {
            var _lst = new ObservableCollection<Option>();
            if (pEmptyOption)
                _lst.Add(new Option { Title = string.Empty, Key = string.Empty });

            if (SysInfo.mCRMDBLookup?.Count > 0) {
                foreach (var item in SysInfo.mCRMDBLookup.Where(x => x.wType == pType && x.wStatus == 'A').OrderBy(item => item.wSeqNo))
                    _lst.Add(new Option { Title = pShowCodeTitle ? (item.wCode + " - " + item.wTitle) : item.wTitle, Key = item.wCode });
            }

            return _lst;
        }

        public static ReadOnlyCollection<Option> LoadAgentIdentity() {
            return new ReadOnlyCollection<Option>(new[] {
                new Option { Key = AUTH_IDENTITY.AUTH, Title = Lang.AuthIdentityAUTH },
                new Option { Key = AUTH_IDENTITY.BOSS, Title = Lang.AuthIdentityBOSS },
                new Option { Key = AUTH_IDENTITY.CLIENT, Title = Lang.AuthIdentityCLIENT },
                new Option { Key = AUTH_IDENTITY.FAMILY, Title = Lang.AuthIdentityFAMILY },
                new Option { Key = AUTH_IDENTITY.OWNER, Title = Lang.AuthIdentityOWNER },
                new Option { Key = AUTH_IDENTITY.PARTNER, Title = Lang.AuthIdentityPARTNER },
                new Option { Key = AUTH_IDENTITY.STAFF, Title = Lang.AuthIdentitySTAFF },
                new Option { Key = AUTH_IDENTITY.WARRANTOR, Title = Lang.AuthIdentityWARRANTOR },
                new Option { Key = AUTH_IDENTITY.ASSISTANT, Title = Lang.AuthIdentityASSISTANT },
                new Option { Key = AUTH_IDENTITY.MARKETNG, Title = Lang.AuthIdentityMARKETING },
                new Option { Key = AUTH_IDENTITY.DIRECTOR, Title = Lang.AuthIdentityDIRECTOR }
            });
        }

        public static ReadOnlyCollection<Option> LoadCalendarType() {
            return new ReadOnlyCollection<Option>(new[] {
                new Option { Key = "Solar", Title = Lang.txtSolarCalendarType },
                new Option { Key = "Lunar", Title = Lang.txtLunarCalendarType }
            });
        }

        public static ReadOnlyCollection<Option> LoadGender(bool pShowCodeTile = true) {
            return new ReadOnlyCollection<Option>(new[] {
                new Option { Key = "Male", Title = (pShowCodeTile ? "Male - " : "") + Lang.txtSexOptM},
                new Option { Key = "Female", Title = (pShowCodeTile ? "Femal - " : "") + Lang.txtSexOptF },
            });
        }
    }
}
