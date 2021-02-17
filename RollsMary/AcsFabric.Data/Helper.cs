using System.Text;

namespace AcsFabric.Data.Helper {

    public static class StringExtension {

        public static string Multiply(this string source, int Multiplier) {
            StringBuilder sb = new StringBuilder(Multiplier * source.Length);
            for (int i = 0; i < Multiplier; i++) {
                sb.Append(source);
            }
            return sb.ToString();
        }
    }
}