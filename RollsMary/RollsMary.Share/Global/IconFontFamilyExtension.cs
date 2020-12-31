using System;
using System.Windows.Markup;

namespace RollsMary.Share.Global.FontFamily {
    public sealed class IconFontFamilyExtension : MarkupExtension {
        private static System.Windows.Media.FontFamily __fontFamily;
        public static System.Windows.Media.FontFamily FontFamily {
            get {
                if (__fontFamily == null)
                    __fontFamily = new System.Windows.Media.FontFamily(new Uri("pack://application:,,,/"), $"/{typeof(IconFontFamilyExtension).Assembly.GetName().Name};component/Resources/Fonts/fonticon.ttf#fonticon");

                return __fontFamily;
            }
        }

        public override object ProvideValue(IServiceProvider serviceProvider) {
            return FontFamily;
        }
    }
}
