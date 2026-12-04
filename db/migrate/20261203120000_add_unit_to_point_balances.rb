# Unit ("points" or "cash") for programs entered by name that are not in the
# reward card catalog. Catalog programs take their unit from the catalog.
class AddUnitToPointBalances < ActiveRecord::Migration[8.1]
  def change
    add_column :point_balances, :unit, :string
  end
end
