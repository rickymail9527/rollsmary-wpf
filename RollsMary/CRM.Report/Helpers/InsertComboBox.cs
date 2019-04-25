using RollsMary.Share.Models;
using System.Collections.Generic;

namespace CRM.Report.Helpers {
    public class InsertComboBox : InsertBase {
        public List<Option> wComboBoxOption { get; set; }

        public Option wSelectOption { get; set; }
    }
}
