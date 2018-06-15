using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers {
    public class NestOption : Option {
        public List<Option> ComboBoxOptions { get; set; }

        public Option wSelectOption { get; set; }
    }

    public class InsertMComboBox : InsertBase {
        public List<Option> ComboBoxOptions { get; set; }

        public Option wSelectOption { get; set; }
    }
}
