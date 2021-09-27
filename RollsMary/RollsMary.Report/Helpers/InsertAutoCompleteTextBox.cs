using RollsMary.Share.Models;
using System.Collections.Generic;

namespace RollsMary.Report.Helpers {
    public class InsertAutoCompleteTextBox : InsertBase {
        public List<Option> wAutoCompleteTextBoxOptions { get; set; }

        public Option wSelectOption { get; set; }
    }
}
