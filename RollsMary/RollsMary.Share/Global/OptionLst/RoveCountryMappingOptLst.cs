using System.Collections.Generic;
using RollsMary.Share.Models;
using RollsMary.Share.Resources;

namespace RollsMary.Share.Global.OptionLst {
    public class RoveCountryMappingOptLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static RoveCountryMappingOptLst() {
            if (SysInfo.RoveCountryMapping.Count > 0) {
                __lst = SysInfo.RoveCountryMapping;

                __lstAll.Add(new Option { Key = "", Title = Lang.txtAll });
                __lstAll.AddRange(__lst);
            }
        }

        public static List<Option> Options { get { return __lst; } }
        public static List<Option> OptionsAll { get { return __lstAll; } }
    }       


    
}
