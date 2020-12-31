using DevExpress.Utils;
using DevExpress.XtraCharts;
using GemBox.Spreadsheet;
using RollsMary.Data.DataContext.ReportContext;
using RollsMary.Share;
using RollsMary.Share.Global;
using RollsMary.Share.Global.Constants;
using RollsMary.Share.Resources;
using System;
using System.Collections.Generic;
using System.Collections.Specialized;
using System.Data.Linq;
using System.Drawing;
using System.Drawing.Imaging;
using System.IO;
using System.Linq;
using System.Threading.Tasks;
using System.Windows;
using System.Windows.Interop;
using System.Windows.Media.Imaging;

namespace RollsMary.Data.Infos.Report.OtherReport {

    public class ChartSeriesModel {

        public string wTitle { get; set; }
        public Color wColor { get; set; }
        public decimal wPoint { get; set; }

    }
}
