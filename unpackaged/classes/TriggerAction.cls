/**
 * @description       : Execute the Trigger handler logic based on Trigger operation type.
 * @author            : Ravi and Yash
 * @group             : BizApps
 * @last modified on  : 02-24-2023
 * @last modified by  : Ravi
**/
public class TriggerAction {
	public interface BeforeInsert {
		void beforeInsert(List<SObject> newList);
	}

	public interface AfterInsert {
		void afterInsert(List<SObject> newList);
	}

	public interface BeforeUpdate {
		void beforeUpdate(List<SObject> newList, List<SObject> oldList);
	}

	public interface AfterUpdate {
		void afterUpdate(List<SObject> newList, List<SObject> oldList);
	}

	public interface BeforeDelete {
		void beforeDelete(List<SObject> oldList);
	}

	public interface AfterDelete {
		void afterDelete(List<SObject> oldList);
	}

	public interface AfterUndelete {
		void afterUndelete(List<SObject> newList);
	}
}