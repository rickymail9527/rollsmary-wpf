using System.Data.Objects;

namespace AcsFabric.Data {

    public class Parameters {

        /// <summary>
        /// Standard stored procedure out parameter helper
        /// Predefine pRtnCode and pErrMsg
        /// pErrMsg format = 'AE-9999: programmer description'
        ///     AE = Application Exception, message will be presented to user
        ///     SE = System Exception, "System Error" will be presented to user
        ///     WO = Warning only
        /// </summary>
        public class SPOutput {
            private ObjectParameter __result = new ObjectParameter("pRtnCode", typeof(int));
            private ObjectParameter __errMsg = new ObjectParameter("pErrMsg", typeof(string));

            public ObjectParameter RtnCode {
                get { return __result; }
                set { __result = value; }
            }

            public ObjectParameter ErrMsg {
                get { return __errMsg; }
                set { __errMsg = value; }
            }

            public int Result {
                get {
                    int _out = -1;
                    int.TryParse(__result.Value.ToString(), out _out);
                    return _out;
                }
            }

            public string Message {
                get { return (string)__errMsg.Value.ToString(); }
            }
        }
    }
}