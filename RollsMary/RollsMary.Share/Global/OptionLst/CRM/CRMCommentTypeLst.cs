using System.Collections.Generic;
using System.Linq;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Global.OptionLst.CRM {
    public class CRMCommentTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static CRMCommentTypeLst() {
            if (SysInfo.mCRMLookUp.Count > 0 && __lst.Count == 0) {
                foreach (var mLookupItem in SysInfo.mCRMLookUp.Where(x => x.wType == "COMPLAINT_TYPE")) {
                    __lst.Add(new Option() { Key = mLookupItem.wCode, Title = mLookupItem.wTitle });
                }
            }

            if (SysInfo.mCRMLookUp.Count > 0 && __lstAll.Count == 0) {
                __lstAll.Add(new Option() { Key = "A", Title = Lang.txtAll });
                foreach (var mLookupItem in SysInfo.mCRMLookUp.Where(x => x.wType == "COMPLAINT_TYPE")) {
                    __lstAll.Add(new Option() { Key = mLookupItem.wCode, Title = mLookupItem.wTitle });
                }
            }
        }

        public static List<Option> Options {
            get {
                return __lst;
            }
        }

        public static List<Option> OptionsAll {
            get {
                return __lstAll;
            }
        }
    }
}
