using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Global.OptionLst {
    public class CRMGolfExpTypeLst {
        public static List<Option> __lst = new List<Option>();

        //OP#1141 修改服務類型            
        static CRMGolfExpTypeLst() {
            __lst.Add(new Option() { Key = " ", Title = string.Empty });
            __lst.Add(new Option() { Key = "COURSE", Title = Lang.txtGolfCourseExp });   //球場費用
            __lst.Add(new Option() { Key = "Driving_Rang", Title = Lang.txtGolfDrivingRangeExp });   //練習場費用
        }

        public static List<Option> Options { get { return __lst; } }
    }
}
