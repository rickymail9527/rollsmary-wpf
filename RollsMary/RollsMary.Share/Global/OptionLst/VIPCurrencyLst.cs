using RollsMary.Share.Models;
using RollsMary.Share.Resources;
using System.Collections.Generic;

namespace RollsMary.Share.Global.OptionLst {
    public class VIPCurrencyLst {

        private static List<Option> __lst = new List<Option>();
        private static List<Option> __lstAll = new List<Option>();

        static VIPCurrencyLst() {
            __lst.Add(new Option() { KeyID = 1, Title = "MOP", wDescr = "MOP-澳門幣-Pataca" });
            __lst.Add(new Option() { KeyID = 2, Title = "HKD", wDescr = "HKD-香港幣-Hong Kong Dollar" });
            __lst.Add(new Option() { KeyID = 3, Title = "CNY", wDescr = "CNY-人民幣-Yuan Renminbi" });
            __lst.Add(new Option() { KeyID = 4, Title = "PHP", wDescr = "PHP-披索-Philippine Piso" });
            __lst.Add(new Option() { KeyID = 5, Title = "USD", wDescr = "USD-美金-US Dollar" });
            __lst.Add(new Option() { KeyID = 6, Title = "KRW", wDescr = "KRW-韓圓-Won" });
            __lst.Add(new Option() { KeyID = 7, Title = "VND", wDescr = "VND-越南盾-Dong" });
            __lst.Add(new Option() { KeyID = 8, Title = "AUD", wDescr = "AUD-澳洲元-Australian Dollar" });
            __lst.Add(new Option() { KeyID = 9, Title = "AED", wDescr = "AED-UAE Dirham" });
            __lst.Add(new Option() { KeyID = 10, Title = "AFN", wDescr = "AFN-Afghani" });
            __lst.Add(new Option() { KeyID = 11, Title = "ALL", wDescr = "ALL-Lek" });
            __lst.Add(new Option() { KeyID = 12, Title = "AMD", wDescr = "AMD-Armenian Dram" });
            __lst.Add(new Option() { KeyID = 13, Title = "ANG", wDescr = "ANG-Netherlands Antillean Guilder" });
            __lst.Add(new Option() { KeyID = 14, Title = "AOA", wDescr = "AOA-Kwanza" });
            __lst.Add(new Option() { KeyID = 15, Title = "ARS", wDescr = "ARS-Argentine Peso" });
            __lst.Add(new Option() { KeyID = 16, Title = "AWG", wDescr = "AWG-Aruban Florin" });
            __lst.Add(new Option() { KeyID = 17, Title = "AZN", wDescr = "AZN-Azerbaijan Manat" });
            __lst.Add(new Option() { KeyID = 18, Title = "BAM", wDescr = "BAM-Convertible Mark" });
            __lst.Add(new Option() { KeyID = 19, Title = "BBD", wDescr = "BBD-Barbados Dollar" });
            __lst.Add(new Option() { KeyID = 20, Title = "BDT", wDescr = "BDT-Taka" });
            __lst.Add(new Option() { KeyID = 21, Title = "BGN", wDescr = "BGN-Bulgarian Lev" });
            __lst.Add(new Option() { KeyID = 22, Title = "BHD", wDescr = "BHD-Bahraini Dinar" });
            __lst.Add(new Option() { KeyID = 23, Title = "BIF", wDescr = "BIF-Burundi Franc" });
            __lst.Add(new Option() { KeyID = 24, Title = "BMD", wDescr = "BMD-Bermudian Dollar" });
            __lst.Add(new Option() { KeyID = 25, Title = "BND", wDescr = "BND-Brunei Dollar" });
            __lst.Add(new Option() { KeyID = 26, Title = "BOB", wDescr = "BOB-Boliviano" });
            __lst.Add(new Option() { KeyID = 27, Title = "BOV", wDescr = "BOV-Mvdol" });
            __lst.Add(new Option() { KeyID = 28, Title = "BRL", wDescr = "BRL-Brazilian Real" });
            __lst.Add(new Option() { KeyID = 29, Title = "BSD", wDescr = "BSD-Bahamian Dollar" });
            __lst.Add(new Option() { KeyID = 30, Title = "BTN", wDescr = "BTN-Ngultrum" });
            __lst.Add(new Option() { KeyID = 31, Title = "BWP", wDescr = "BWP-Pula" });
            __lst.Add(new Option() { KeyID = 32, Title = "BYN", wDescr = "BYN-Belarusian Ruble" });
            __lst.Add(new Option() { KeyID = 33, Title = "BZD", wDescr = "BZD-Belize Dollar" });
            __lst.Add(new Option() { KeyID = 34, Title = "CAD", wDescr = "CAD-Canadian Dollar" });
            __lst.Add(new Option() { KeyID = 35, Title = "CDF", wDescr = "CDF-Congolese Franc" });
            __lst.Add(new Option() { KeyID = 36, Title = "CHE", wDescr = "CHE-WIR Euro" });
            __lst.Add(new Option() { KeyID = 37, Title = "CHF", wDescr = "CHF-Swiss Franc" });
            __lst.Add(new Option() { KeyID = 38, Title = "CHW", wDescr = "CHW-WIR Franc" });
            __lst.Add(new Option() { KeyID = 39, Title = "CLF", wDescr = "CLF-Unidad de Fomento" });
            __lst.Add(new Option() { KeyID = 40, Title = "CLP", wDescr = "CLP-Chilean Peso" });
            __lst.Add(new Option() { KeyID = 41, Title = "COP", wDescr = "COP-Colombian Peso" });
            __lst.Add(new Option() { KeyID = 42, Title = "COU", wDescr = "COU-Unidad de Valor Real" });
            __lst.Add(new Option() { KeyID = 43, Title = "CRC", wDescr = "CRC-Costa Rican Colon" });
            __lst.Add(new Option() { KeyID = 44, Title = "CUC", wDescr = "CUC-Peso Convertible" });
            __lst.Add(new Option() { KeyID = 45, Title = "CUP", wDescr = "CUP-Cuban Peso" });
            __lst.Add(new Option() { KeyID = 46, Title = "CVE", wDescr = "CVE-Cabo Verde Escudo" });
            __lst.Add(new Option() { KeyID = 47, Title = "CZK", wDescr = "CZK-Czech Koruna" });
            __lst.Add(new Option() { KeyID = 48, Title = "DJF", wDescr = "DJF-Djibouti Franc" });
            __lst.Add(new Option() { KeyID = 49, Title = "DKK", wDescr = "DKK-Danish Krone" });
            __lst.Add(new Option() { KeyID = 50, Title = "DOP", wDescr = "DOP-Dominican Peso" });
            __lst.Add(new Option() { KeyID = 51, Title = "DZD", wDescr = "DZD-Algerian Dinar" });
            __lst.Add(new Option() { KeyID = 52, Title = "EGP", wDescr = "EGP-Egyptian Pound" });
            __lst.Add(new Option() { KeyID = 53, Title = "ERN", wDescr = "ERN-Nakfa" });
            __lst.Add(new Option() { KeyID = 54, Title = "ETB", wDescr = "ETB-Ethiopian Birr" });
            __lst.Add(new Option() { KeyID = 55, Title = "EUR", wDescr = "EUR-Euro" });
            __lst.Add(new Option() { KeyID = 56, Title = "FJD", wDescr = "FJD-Fiji Dollar" });
            __lst.Add(new Option() { KeyID = 57, Title = "FKP", wDescr = "FKP-Falkland Islands Pound" });
            __lst.Add(new Option() { KeyID = 58, Title = "GBP", wDescr = "GBP-Pound Sterling" });
            __lst.Add(new Option() { KeyID = 59, Title = "GEL", wDescr = "GEL-Lari" });
            __lst.Add(new Option() { KeyID = 60, Title = "GHS", wDescr = "GHS-Ghana Cedi" });
            __lst.Add(new Option() { KeyID = 61, Title = "GIP", wDescr = "GIP-Gibraltar Pound" });
            __lst.Add(new Option() { KeyID = 62, Title = "GMD", wDescr = "GMD-Dalasi" });
            __lst.Add(new Option() { KeyID = 63, Title = "GNF", wDescr = "GNF-Guinean Franc" });
            __lst.Add(new Option() { KeyID = 64, Title = "GTQ", wDescr = "GTQ-Quetzal" });
            __lst.Add(new Option() { KeyID = 65, Title = "GYD", wDescr = "GYD-Guyana Dollar" });
            __lst.Add(new Option() { KeyID = 66, Title = "HNL", wDescr = "HNL-Lempira" });
            __lst.Add(new Option() { KeyID = 67, Title = "HRK", wDescr = "HRK-Kuna" });
            __lst.Add(new Option() { KeyID = 68, Title = "HTG", wDescr = "HTG-Gourde" });
            __lst.Add(new Option() { KeyID = 69, Title = "HUF", wDescr = "HUF-Forint" });
            __lst.Add(new Option() { KeyID = 70, Title = "IDR", wDescr = "IDR-Rupiah" });
            __lst.Add(new Option() { KeyID = 71, Title = "ILS", wDescr = "ILS-New Israeli Sheqel" });
            __lst.Add(new Option() { KeyID = 72, Title = "INR", wDescr = "INR-Indian Rupee" });
            __lst.Add(new Option() { KeyID = 73, Title = "IQD", wDescr = "IQD-Iraqi Dinar" });
            __lst.Add(new Option() { KeyID = 74, Title = "IRR", wDescr = "IRR-Iranian Rial" });
            __lst.Add(new Option() { KeyID = 75, Title = "ISK", wDescr = "ISK-Iceland Krona" });
            __lst.Add(new Option() { KeyID = 76, Title = "JMD", wDescr = "JMD-Jamaican Dollar" });
            __lst.Add(new Option() { KeyID = 77, Title = "JOD", wDescr = "JOD-Jordanian Dinar" });
            __lst.Add(new Option() { KeyID = 78, Title = "JPY", wDescr = "JPY-Yen" });
            __lst.Add(new Option() { KeyID = 79, Title = "KES", wDescr = "KES-Kenyan Shilling" });
            __lst.Add(new Option() { KeyID = 80, Title = "KGS", wDescr = "KGS-Som" });
            __lst.Add(new Option() { KeyID = 81, Title = "KHR", wDescr = "KHR-Riel" });
            __lst.Add(new Option() { KeyID = 82, Title = "KMF", wDescr = "KMF-Comorian Franc " });
            __lst.Add(new Option() { KeyID = 83, Title = "KPW", wDescr = "KPW-North Korean Won" });
            __lst.Add(new Option() { KeyID = 84, Title = "KWD", wDescr = "KWD-Kuwaiti Dinar" });
            __lst.Add(new Option() { KeyID = 85, Title = "KYD", wDescr = "KYD-Cayman Islands Dollar" });
            __lst.Add(new Option() { KeyID = 86, Title = "KZT", wDescr = "KZT-Tenge" });
            __lst.Add(new Option() { KeyID = 87, Title = "LAK", wDescr = "LAK-Lao Kip" });
            __lst.Add(new Option() { KeyID = 88, Title = "LBP", wDescr = "LBP-Lebanese Pound" });
            __lst.Add(new Option() { KeyID = 89, Title = "LKR", wDescr = "LKR-Sri Lanka Rupee" });
            __lst.Add(new Option() { KeyID = 90, Title = "LRD", wDescr = "LRD-Liberian Dollar" });
            __lst.Add(new Option() { KeyID = 91, Title = "LSL", wDescr = "LSL-Loti" });
            __lst.Add(new Option() { KeyID = 92, Title = "LYD", wDescr = "LYD-Libyan Dinar" });
            __lst.Add(new Option() { KeyID = 93, Title = "MAD", wDescr = "MAD-Moroccan Dirham" });
            __lst.Add(new Option() { KeyID = 94, Title = "MDL", wDescr = "MDL-Moldovan Leu" });
            __lst.Add(new Option() { KeyID = 95, Title = "MGA", wDescr = "MGA-Malagasy Ariary" });
            __lst.Add(new Option() { KeyID = 96, Title = "MKD", wDescr = "MKD-Denar" });
            __lst.Add(new Option() { KeyID = 97, Title = "MMK", wDescr = "MMK-Kyat" });
            __lst.Add(new Option() { KeyID = 98, Title = "MNT", wDescr = "MNT-Tugrik" });
            __lst.Add(new Option() { KeyID = 99, Title = "MRU", wDescr = "MRU-Ouguiya" });
            __lst.Add(new Option() { KeyID = 100, Title = "MUR", wDescr = "MUR-Mauritius Rupee" });
            __lst.Add(new Option() { KeyID = 101, Title = "MVR", wDescr = "MVR-Rufiyaa" });
            __lst.Add(new Option() { KeyID = 102, Title = "MWK", wDescr = "MWK-Malawi Kwacha" });
            __lst.Add(new Option() { KeyID = 103, Title = "MXN", wDescr = "MXN-Mexican Peso" });
            __lst.Add(new Option() { KeyID = 104, Title = "MXV", wDescr = "MXV-Mexican Unidad de Inversion (UDI)" });
            __lst.Add(new Option() { KeyID = 105, Title = "MYR", wDescr = "MYR-Malaysian Ringgit" });
            __lst.Add(new Option() { KeyID = 106, Title = "MZN", wDescr = "MZN-Mozambique Metical" });
            __lst.Add(new Option() { KeyID = 107, Title = "NAD", wDescr = "NAD-Namibia Dollar" });
            __lst.Add(new Option() { KeyID = 108, Title = "NGN", wDescr = "NGN-Naira" });
            __lst.Add(new Option() { KeyID = 109, Title = "NIO", wDescr = "NIO-Cordoba Oro" });
            __lst.Add(new Option() { KeyID = 110, Title = "NOK", wDescr = "NOK-Norwegian Krone" });
            __lst.Add(new Option() { KeyID = 111, Title = "NPR", wDescr = "NPR-Nepalese Rupee" });
            __lst.Add(new Option() { KeyID = 112, Title = "NZD", wDescr = "NZD-New Zealand Dollar" });
            __lst.Add(new Option() { KeyID = 113, Title = "OMR", wDescr = "OMR-Rial Omani" });
            __lst.Add(new Option() { KeyID = 114, Title = "PAB", wDescr = "PAB-Balboa" });
            __lst.Add(new Option() { KeyID = 115, Title = "PEN", wDescr = "PEN-Sol" });
            __lst.Add(new Option() { KeyID = 116, Title = "PGK", wDescr = "PGK-Kina" });
            __lst.Add(new Option() { KeyID = 117, Title = "PKR", wDescr = "PKR-Pakistan Rupee" });
            __lst.Add(new Option() { KeyID = 118, Title = "PLN", wDescr = "PLN-Zloty" });
            __lst.Add(new Option() { KeyID = 119, Title = "PYG", wDescr = "PYG-Guarani" });
            __lst.Add(new Option() { KeyID = 120, Title = "QAR", wDescr = "QAR-Qatari Rial" });
            __lst.Add(new Option() { KeyID = 121, Title = "RON", wDescr = "RON-Romanian Leu" });
            __lst.Add(new Option() { KeyID = 122, Title = "RSD", wDescr = "RSD-Serbian Dinar" });
            __lst.Add(new Option() { KeyID = 123, Title = "RUB", wDescr = "RUB-Russian Ruble" });
            __lst.Add(new Option() { KeyID = 124, Title = "RWF", wDescr = "RWF-Rwanda Franc" });
            __lst.Add(new Option() { KeyID = 125, Title = "SAR", wDescr = "SAR-Saudi Riyal" });
            __lst.Add(new Option() { KeyID = 126, Title = "SBD", wDescr = "SBD-Solomon Islands Dollar" });
            __lst.Add(new Option() { KeyID = 127, Title = "SCR", wDescr = "SCR-Seychelles Rupee" });
            __lst.Add(new Option() { KeyID = 128, Title = "SDG", wDescr = "SDG-Sudanese Pound" });
            __lst.Add(new Option() { KeyID = 129, Title = "SEK", wDescr = "SEK-Swedish Krona" });
            __lst.Add(new Option() { KeyID = 130, Title = "SGD", wDescr = "SGD-Singapore Dollar" });
            __lst.Add(new Option() { KeyID = 131, Title = "SHP", wDescr = "SHP-Saint Helena Pound" });
            __lst.Add(new Option() { KeyID = 132, Title = "SLL", wDescr = "SLL-Leone" });
            __lst.Add(new Option() { KeyID = 133, Title = "SOS", wDescr = "SOS-Somali Shilling" });
            __lst.Add(new Option() { KeyID = 134, Title = "SRD", wDescr = "SRD-Surinam Dollar" });
            __lst.Add(new Option() { KeyID = 135, Title = "SSP", wDescr = "SSP-South Sudanese Pound" });
            __lst.Add(new Option() { KeyID = 136, Title = "STN", wDescr = "STN-Dobra" });
            __lst.Add(new Option() { KeyID = 137, Title = "SVC", wDescr = "SVC-El Salvador Colon" });
            __lst.Add(new Option() { KeyID = 138, Title = "SYP", wDescr = "SYP-Syrian Pound" });
            __lst.Add(new Option() { KeyID = 139, Title = "SZL", wDescr = "SZL-Lilangeni" });
            __lst.Add(new Option() { KeyID = 140, Title = "THB", wDescr = "THB-Baht" });
            __lst.Add(new Option() { KeyID = 141, Title = "TJS", wDescr = "TJS-Somoni" });
            __lst.Add(new Option() { KeyID = 142, Title = "TMT", wDescr = "TMT-Turkmenistan New Manat" });
            __lst.Add(new Option() { KeyID = 143, Title = "TND", wDescr = "TND-Tunisian Dinar" });
            __lst.Add(new Option() { KeyID = 144, Title = "TOP", wDescr = "TOP-Pa’anga" });
            __lst.Add(new Option() { KeyID = 145, Title = "TRY", wDescr = "TRY-Turkish Lira" });
            __lst.Add(new Option() { KeyID = 146, Title = "TTD", wDescr = "TTD-Trinidad and Tobago Dollar" });
            __lst.Add(new Option() { KeyID = 147, Title = "TWD", wDescr = "TWD-New Taiwan Dollar" });
            __lst.Add(new Option() { KeyID = 148, Title = "TZS", wDescr = "TZS-Tanzanian Shilling" });
            __lst.Add(new Option() { KeyID = 149, Title = "UAH", wDescr = "UAH-Hryvnia" });
            __lst.Add(new Option() { KeyID = 150, Title = "UGX", wDescr = "UGX-Uganda Shilling" });
            __lst.Add(new Option() { KeyID = 151, Title = "UYI", wDescr = "UYI-Uruguay Peso en Unidades Indexadas (URUIURUI)" });
            __lst.Add(new Option() { KeyID = 152, Title = "UYU", wDescr = "UYU-Peso Uruguayo" });
            __lst.Add(new Option() { KeyID = 153, Title = "UZS", wDescr = "UZS-Uzbekistan Sum" });
            __lst.Add(new Option() { KeyID = 154, Title = "VEF", wDescr = "VEF-Bolívar" });
            __lst.Add(new Option() { KeyID = 155, Title = "VUV", wDescr = "VUV-Vatu" });
            __lst.Add(new Option() { KeyID = 156, Title = "WST", wDescr = "WST-Tala" });
            __lst.Add(new Option() { KeyID = 157, Title = "XAF", wDescr = "XAF-CFA Franc BEAC" });
            __lst.Add(new Option() { KeyID = 158, Title = "XAG", wDescr = "XAG-Silver" });
            __lst.Add(new Option() { KeyID = 159, Title = "XAU", wDescr = "XAU-Gold" });
            __lst.Add(new Option() { KeyID = 164, Title = "XCD", wDescr = "XCD-East Caribbean Dollar" });
            __lst.Add(new Option() { KeyID = 165, Title = "XDR", wDescr = "XDR-SDR (Special Drawing Right)" });
            __lst.Add(new Option() { KeyID = 166, Title = "XOF", wDescr = "XOF-CFA Franc BCEAO" });
            __lst.Add(new Option() { KeyID = 167, Title = "XPD", wDescr = "XPD-Palladium" });
            __lst.Add(new Option() { KeyID = 168, Title = "XPF", wDescr = "XPF-CFP Franc" });
            __lst.Add(new Option() { KeyID = 169, Title = "XPT", wDescr = "XPT-Platinum" });
            __lst.Add(new Option() { KeyID = 170, Title = "XSU", wDescr = "XSU-Sucre" });
            __lst.Add(new Option() { KeyID = 171, Title = "XUA", wDescr = "XUA-ADB Unit of Account" });
            __lst.Add(new Option() { KeyID = 172, Title = "YER", wDescr = "YER-Yemeni Rial" });
            __lst.Add(new Option() { KeyID = 173, Title = "ZAR", wDescr = "ZAR-Rand" });
            __lst.Add(new Option() { KeyID = 174, Title = "ZMW", wDescr = "ZMW-Zambian Kwacha" });
            __lst.Add(new Option() { KeyID = 175, Title = "ZWL", wDescr = "ZWL-Zimbabwe Dollar" });



            __lstAll.Add(new Option() { Key = string.Empty, Title = Lang.global_txtAll });
            __lstAll.AddRange(__lst);

        }

        public static List<Option> Options { get { return __lst; } }

        public static List<Option> OptionsAll { get { return __lstAll; } }


    }
}
