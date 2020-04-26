using RollsMary.Base.Helpers;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.CRMRptOptionLst {
    public class DeptReqRoomDeptLst : OptionLstBase {
        public DeptReqRoomDeptLst() {
            if (Options == null) {
                Options = new List<Option> {
                    new Option{Key = string.Empty,Title = string.Empty},
                    new Option{Key="DEVELOP",Title=Lang.action_MDROOM_Type },
                    new Option{Key="ROOM",Title=Lang.action_CSROOM_type },
                    new Option{Key="HOUSEKEEPER",Title=Lang.action_VIPROOM_Type}
                };
            }
        }
    }
}
