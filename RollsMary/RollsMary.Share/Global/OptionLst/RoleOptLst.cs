using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Linq;

namespace RollsMary.Share.Global.OptionLst {

    public class RoleOptLst {
        private static List<Option> __clst = new List<Option>();
        private static List<Option> __clstAll = new List<Option>();

        public static List<Option> Options {
            get {
                if (SysInfo.mRole.Count > 0 && __clst.Count == 0) {
                    foreach (mRoleModel item in SysInfo.mRole.OrderBy(x => x.wTitle)) {
                        __clst.Add(new Option() { Key = item.wRoleCd, Title = item.wTitle });
                    }
                }
                return __clst;
            }
        }

        public static List<Option> OptionsAll {
            get {
                if (SysInfo.mRole.Count > 0 && __clst.Count == 0) {
                    __clstAll.Add(new Option() { Key = "", Title = Lang.global_txtSelectAll });
                    foreach (mRoleModel item in SysInfo.mRole) {
                        __clst.Add(new Option() { Key = item.wRoleCd, Title = item.wTitle });
                    }
                }
                return __clstAll;
            }
        }
    }
}