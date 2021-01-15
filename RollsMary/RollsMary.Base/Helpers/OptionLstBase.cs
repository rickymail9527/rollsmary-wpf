using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;

namespace RollsMary.Base.Helpers {

    public class OptionLstBase {
        private List<Option> __lstAll = new List<Option>();

        public List<Option> Options { get; set; }

        public List<Option> OptionsAll {
            get {
                if (__lstAll.Count == 0 && Options != null && Options.Count > 0) {
                    __lstAll.Add(new Option() { Key = String.Empty, Title = Lang.global_txtAll });
                    foreach (Option item in Options) {
                        __lstAll.Add(new Option() { Key = item.Key, Title = item.Title });
                    }                    
                }
                return __lstAll;
            }
        }
    }
}