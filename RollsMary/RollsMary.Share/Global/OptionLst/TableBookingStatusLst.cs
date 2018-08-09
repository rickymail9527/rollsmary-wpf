using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {

    public class TableBookingStatusLst {
        private static List<Option> __lst = new List<Option>();

        static TableBookingStatusLst() {
            __lst.Add(new Option() { Key = "EMPTY", Title = Lang.txtTableBookingStatus_Empty, Color = new SolidColorBrush(Color.FromRgb(195, 195, 192)) }); // Colors.DarkGreen
            __lst.Add(new Option() { Key = "BOOKED", Title = Lang.txtTableBookingStatus_Booked, Color = new SolidColorBrush(Color.FromRgb(249, 90, 66)) }); // Colors.Blue
            __lst.Add(new Option() { Key = "OCCUPIED", Title = Lang.txtTableBookingStatus_Occupied, Color = new SolidColorBrush(Color.FromRgb(125, 177, 89)) }); // old Colors.Red
            __lst.Add(new Option() { Key = "OCC_TABLE", Title = Lang.txtOccupiedTable, Color = new SolidColorBrush(Color.FromRgb(239, 249, 66)) });
        }

        public static List<Option> Options { get { return __lst; } }
    }
}