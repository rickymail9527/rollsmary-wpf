using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers {
    public class InsertListBox : InsertBase {
        public List<Option> wListBoxOption { get; set; }

        public Option wSelectOption { get; set; }

        private int __wSelectIndex;
        public int wSelectIndex {
            get { return __wSelectIndex; }
            set { Set(() => wSelectIndex, ref __wSelectIndex, value); }
        }

        private bool __wIsVisible = true;
        public bool wIsVisible {
            get { return __wIsVisible; }
            set { Set(() => wIsVisible, ref __wIsVisible, value); }
        }
    }
}
