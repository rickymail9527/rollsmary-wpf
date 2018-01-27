using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Report.Helpers.RptOptionLst {
    public class RptSeasonLst : RollsMary.Base.Helpers.OptionLstBase {
        public RptSeasonLst() {
            if (Options == null) {
                Options = new List<Option>();
                Options.Add(new Option() { Key = "1",Title=Lang.txtSeason1 });
                Options.Add(new Option() { Key="2",Title=Lang.txtSeason2 });
                Options.Add(new Option() { Key="3",Title=Lang.txtSeason3 });
                Options.Add(new Option() { Key="4",Title=Lang.txtSeason4});
            }
        }
    }
}
