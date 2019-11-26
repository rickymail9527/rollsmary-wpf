using System;
using System.Globalization;
using System.Windows.Controls;

namespace RollsMary.Base.Model {
    public class AmountRuleModel : ValidationRule {
        private int _min;
        private int _max;

        public AmountRuleModel() {

        }

        public int Min {
            get { return _min; }
            set { _min = value; }
        }

        public int Max {
            get { return _max; }
            set { _max = value; }
        }

        public override ValidationResult Validate(object value, CultureInfo cultureInfo) {
            double amount = 0;

            try {
                if (((string)value).Length > 0)
                    amount = double.Parse((String)value);
            }
            catch (Exception e) {
                return new ValidationResult(false, "Illegal characters or " + e.Message);
            }

            if ((amount < Min) || (amount > Max)) {
                return new ValidationResult(false,
                  "Please enter amount in the range: " + Min + " - " + Max + ".");
            }
            else {
                return new ValidationResult(true, null);
            }
        }
    }
}
