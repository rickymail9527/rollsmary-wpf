using RollsMary.Base.Helpers;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers.RptOptionLst {
    class RollSourceLst : OptionLstBase {
        public RollSourceLst() {
            if (Options == null) {
                Options = new List<Option>();
                foreach (RollSourceModel iou in RollsMary.Share.Global.OptionLst.RollSource.Options_RollSource_All)
                    Options.Add(new Option(){ Key=iou.Key,Title = iou.Title});
            }
        }

    }

    class RollSourceLst_DICJ : OptionLstBase {
        public RollSourceLst_DICJ() {
            if (Options == null) {
                Options = new List<Option>();
                foreach (RollSourceModel iou in RollsMary.Share.Global.OptionLst.RollSource.Options_RollSource_DICJ)
                    Options.Add(new Option() { Key = iou.Key, Title = iou.Title });
            }
        }

    }
}
