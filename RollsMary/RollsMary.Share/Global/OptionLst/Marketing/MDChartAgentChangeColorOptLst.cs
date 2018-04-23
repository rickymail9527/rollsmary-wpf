using RollsMary.Share.Models;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst.Marketing {
    public class MDChartAgentChangeColorOptLst {
        private static List<Option> __lstColor = new List<Option>();

        public static List<Option> OptionsColor { get { return __lstColor; } }

        static MDChartAgentChangeColorOptLst() {
            __lstColor.Add(new Option() { Key = "1", Title = "#2664BF", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#2664BF")), wDescr = "2664BF Mariner" });
            __lstColor.Add(new Option() { Key = "2", Title = "#3CB28B", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#3CB28B")), wDescr = "3CB28B Keppel" });
            __lstColor.Add(new Option() { Key = "4", Title = "#CD7E8B", Color = (SolidColorBrush)(new BrushConverter().ConvertFrom("#CD7E8B")), wDescr = "CD7E8B Puce" });
        }
    }
}
