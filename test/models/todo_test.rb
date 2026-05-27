require "test_helper"

class TodoTest < ActiveSupport::TestCase
  test "is invalid when description is empty" do
    todo = Todo.new(description: "")
    assert_not todo.valid?
    assert_includes todo.errors[:description], "can't be blank"
  end

  test "is invalid when description is only whitespace" do
    todo = Todo.new(description: "   ")
    assert_not todo.valid?
    assert_includes todo.errors[:description], "can't be blank"
  end

  test "is valid with a non-blank description" do
    todo = Todo.new(description: "buy milk")
    assert todo.valid?
  end
end
