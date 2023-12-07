using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers {
    public class InsertComboBox : InsertBase {
        public List<Option> wComboBoxOption { get; set; }

        public Option wSelectOption { get; set; }

        private int __wSelectIndex;
        public int wSelectIndex {
            get { return __wSelectIndex; }
            set { Set(() => wSelectIndex, ref __wSelectIndex, value); }
        }
    }
}
