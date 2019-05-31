using System.ServiceModel;

namespace RollsMary.Wcf.Extension {

    public class SelfContext : IExtension<OperationContext> {

        //The "current" custom context
        public static SelfContext Current {
            get { return OperationContext.Current.Extensions.Find<SelfContext>(); }
        }

        #region IExtension<OperationContext> Members

        public void Attach(OperationContext owner) {
            //no-op
        }

        public void Detach(OperationContext owner) {
            //no-op
        }

        #endregion IExtension<OperationContext> Members

        //You can have lots more of these -- this is the stuff that you
        //want to store on your custom context

        public bool CheckRequest {
            get;
            set;
        }

        public string Ip {
            get;
            set;
        }
    }
}