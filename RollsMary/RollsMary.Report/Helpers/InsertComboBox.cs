using RollsMary.Share.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace RollsMary.Report.Helpers {
    public class InsertComboBox : InsertBase {
        public List<Option> wComboBoxOption { get; set; }

        public Option wSelectOption { get; set; }
    }
}
