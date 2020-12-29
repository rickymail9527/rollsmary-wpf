using RollsMary.Share.Models;
using System.Collections.Generic;

namespace CRM.Report.Helpers {
    public class InsertListBox : InsertBase {
        public List<Option> wListBoxOption { get; set; }

        public Option wSelectOption { get; set; }
    }
}
