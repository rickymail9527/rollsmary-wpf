using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Windows.Media;

namespace RollsMary.Share.Global.OptionLst {

    public class FloorPlanCustTypeLst {
        private static List<Option> __BPlayLst = new List<Option>();
        private static List<Option> __telBOrOperateLst = new List<Option>();
        private static List<Option> __allLst = new List<Option>();

        static FloorPlanCustTypeLst() {
            //For BPlay
            __BPlayLst.Add(new Option() { Key = "B", Title = Lang.txtBNumber, Color = new SolidColorBrush(Color.FromArgb(255, 231, 165, 166)) });
            __BPlayLst.Add(new Option() { Key = "BX", Title = Lang.global_txtShortenOperation + Lang.txtCRMRollingB, Color = new SolidColorBrush(Color.FromArgb(255, 155, 77, 78)) });
            __BPlayLst.Add(new Option() { Key = "BL", Title = Lang.global_txtBNumberLimit, Color = new SolidColorBrush(Color.FromArgb(255, 250, 45, 72)) });
            __BPlayLst.Add(new Option() { Key = "", Title = Lang.global_txtNormal + Lang.global_txtCustomer, Color = new SolidColorBrush(Color.FromRgb(195, 195, 192)) });
            __BPlayLst.Add(new Option() { Key = "EMPTY", Title = "", Color = new SolidColorBrush(Colors.Transparent) });

            //TelBet
            __telBOrOperateLst.Add(new Option() { Key = "EXOP", Title = Lang.global_txtOperateExternal, Color = new SolidColorBrush(Color.FromArgb(255, 125, 177, 89)) });
            __telBOrOperateLst.Add(new Option() { Key = "OP", Title = Lang.global_txtOperate, Color = new SolidColorBrush(Color.FromArgb(255, 239, 249, 66)) });
            __telBOrOperateLst.Add(new Option() { Key = "TELB", Title = Lang.global_txtTelB, Color = new SolidColorBrush(Color.FromArgb(255, 198, 180, 238)) });
            __telBOrOperateLst.Add(new Option() { Key = "CNY", Title = Lang.txtCNY, Color = new SolidColorBrush(Color.FromArgb(255, 243, 167, 91)) });
            __telBOrOperateLst.Add(new Option() { Key = "", Title = Lang.global_txtNormal + Lang.global_txtCustomer, Color = new SolidColorBrush(Color.FromRgb(195, 195, 192)) });
            __telBOrOperateLst.Add(new Option() { Key = "EMPTY", Title = "", Color = new SolidColorBrush(Colors.Transparent) });

            //All
            __allLst.Add(new Option() { Key = "B", Title = Lang.txtBNumber, Color = new SolidColorBrush(Color.FromArgb(255, 231, 165, 166)) });
            __allLst.Add(new Option() { Key = "BX", Title = Lang.global_txtShortenOperation + Lang.txtCRMRollingB, Color = new SolidColorBrush(Color.FromArgb(255, 155, 77, 78)) });
            __allLst.Add(new Option() { Key = "BL", Title = Lang.global_txtBNumberLimit, Color = new SolidColorBrush(Color.FromArgb(255, 250, 45, 72)) });
            //For Operate
            __allLst.Add(new Option() { Key = "EXOP", Title = Lang.global_txtOperateExternal, Color = new SolidColorBrush(Color.FromArgb(255, 125, 177, 89)) });
            __allLst.Add(new Option() { Key = "OP", Title = Lang.global_txtOperate, Color = new SolidColorBrush(Color.FromArgb(255, 239, 249, 66)) });
            //TelBet
            __allLst.Add(new Option() { Key = "TELB", Title = Lang.global_txtTelB, Color = new SolidColorBrush(Color.FromArgb(255, 198, 180, 238)) });
            __allLst.Add(new Option() { Key = "CNY", Title = Lang.txtCNY, Color = new SolidColorBrush(Color.FromArgb(255, 243, 167, 91)) });
            __allLst.Add(new Option() { Key = "", Title = Lang.global_txtNormal + Lang.global_txtCustomer, Color = new SolidColorBrush(Color.FromRgb(195, 195, 192)) });
        }

        public static ReadOnlyCollection<Option> BPlayOptions { get { return new ReadOnlyCollection<Option>(__BPlayLst); } }
        public static ReadOnlyCollection<Option> TelBOrOperateOptions { get { return new ReadOnlyCollection<Option>(__telBOrOperateLst); } }
        public static ReadOnlyCollection<Option> AllOptions { get { return new ReadOnlyCollection<Option>(__allLst); } }
    }
}