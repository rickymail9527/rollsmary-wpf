using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {

    public class FloorPlanTableTypeLst {
        private static List<Option> __lst = new List<Option>();
        private static List<Option> __titleLst = new List<Option>();

        static FloorPlanTableTypeLst() {
            __lst.Add(new Option() { Key = "BOOKED", Title = Lang.global_txtBooked, Color = new SolidColorBrush(Color.FromRgb(249, 90, 66)) });
            // __lst.Add(new Option() { Key = "", Title = Lang.global_txtNormal + Lang.global_txtTable, Color = new SolidColorBrush(Colors.DarkGreen) });
            __lst.Add(new Option() { Key = "OCCUPIED", Title = Lang.TableBookingStatus_Occupied, Color = new SolidColorBrush(Color.FromRgb(125, 177, 89)) });
            __lst.Add(new Option() { Key = "EMPTY", Title = Lang.txtTableBookingStatus_Empty + "/" + Lang.global_txtClosing, Color = new SolidColorBrush(Color.FromRgb(195, 195, 192)) });
            __lst.Add(new Option() { Key = "OCC_TABLE", Title = Lang.global_txtBookTable, Color = new SolidColorBrush(Color.FromRgb(239, 249, 66)) });


            //__titleLst.Add(new Option() { Key = "IN_USE", Title = Lang.global_txtBooked, Color = new SolidColorBrush(Colors.Red) });
            //__titleLst.Add(new Option() { Key = "", Title = Lang.global_txtBooked, Color = new SolidColorBrush(Colors.White) });
            __titleLst.Add(new Option() { Key = "BOOKED", Title = Lang.global_txtBooked, Color = new SolidColorBrush(Color.FromRgb(249, 90, 66)) });
            __titleLst.Add(new Option() { Key = "OCCUPIED", Title = Lang.TableBookingStatus_Occupied, Color = new SolidColorBrush(Color.FromRgb(125, 177, 89)) });
            __titleLst.Add(new Option() { Key = "EMPTY", Title = Lang.txtTableBookingStatus_Empty + "/" + Lang.global_txtClosing, Color = new SolidColorBrush(Color.FromRgb(195, 195, 192)) });
            __titleLst.Add(new Option() { Key = "OCC_TABLE", Title = Lang.global_txtBookTable, Color = new SolidColorBrush(Color.FromRgb(239, 249, 66)) });

        }

        public static ReadOnlyCollection<Option> Options { get { return new ReadOnlyCollection<Option>(__lst); } }
        public static ReadOnlyCollection<Option> TitleOptions { get { return new ReadOnlyCollection<Option>(__titleLst); } }
    }
}