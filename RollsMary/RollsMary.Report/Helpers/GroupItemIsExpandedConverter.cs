using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Data;
using RollsMary.Report.ReportService;

namespace RollsMary.Report.Helpers {
    public sealed class GroupItemIsExpandedConverter : IValueConverter {
        public object Convert(object value, Type targetType, object parameter, CultureInfo culture) {
            bool _isExpended = false;
            if (value != null && value is CollectionViewGroup) {
                CollectionViewGroup _vg = (CollectionViewGroup)value;
                if (_vg.Items.FirstOrDefault() != null && _vg.Items.FirstOrDefault() is GetReportListResult) {
                    _isExpended = ((GetReportListResult)_vg.Items.FirstOrDefault()).IsExpanded;
                }
            }
            return _isExpended;
        }

        public object ConvertBack(object value, Type targetType, object parameter, CultureInfo culture) {
            throw new NotImplementedException();
        }
    }
}
