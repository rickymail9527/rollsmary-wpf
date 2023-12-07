using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Global.OptionLst {

    /// <summary>
    /// CounterBalV2-->籌碼代號List
    /// </summary>
    public class ChipCodeTypeOptLst {

        private static List<Option> __lst = new List<Option>();

        static ChipCodeTypeOptLst() {
            __lst.Add(new Option() { Key = "A", Title = "A" });
            __lst.Add(new Option() { Key = "B", Title = "B"});
        }

        public static List<Option> Options { get { return __lst; } }

    }
}