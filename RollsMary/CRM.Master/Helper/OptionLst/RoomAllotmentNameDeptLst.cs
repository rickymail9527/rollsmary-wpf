using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.ObjectModel;

namespace CRM.Master.Helper.OptionLst {
    public static class RoomAllotmentNameDeptLst {
        public static ObservableCollection<Option> Get() {
            return new ObservableCollection<Option> {
                new Option { Key = "DEVELOP", Title = Lang.txtMDDeptTitle },
                new Option { Key = "ROOM", Title = Lang.txtServiceDpt }
            };
        }
    }
}
