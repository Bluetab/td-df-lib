defmodule TdDfLib.ParserTest do
  use ExUnit.Case

  import TdDfLib.Factory
  alias TdDfLib.Parser

  @field_name "field_name"
  @atom_field_name String.to_atom(@field_name)

  describe "format_content/1" do
    test "format fixed values translated in a different language than the request" do
      content = %{"i18n" => %{"value" => "C-a ENG", "origin" => "user"}}

      schema = [
        %{
          "cardinality" => "?",
          "group" => "group",
          "label" => "Checkbox String",
          "name" => "i18n",
          "type" => "string",
          "values" => %{"fixed" => ["C-a"]},
          "widget" => "dropdown"
        }
      ]

      CacheHelpers.put_i18n_message("en", %{
        message_id: "fields.Checkbox String.C-a",
        definition: "C-a ENG"
      })

      assert %{"i18n" => %{"value" => "C-a", "origin" => "user"}} =
               Parser.format_content(%{
                 content: content,
                 content_schema: schema,
                 domain_ids: [],
                 lang: "es"
               })
    end

    test "prefer a translation in the requested language over a conflicting locale" do
      content = %{"i18n" => %{"value" => "same", "origin" => "user"}}

      schema = [
        %{
          "cardinality" => "?",
          "group" => "group",
          "label" => "Checkbox String",
          "name" => "i18n",
          "type" => "string",
          "values" => %{"fixed" => ["one", "two"]},
          "widget" => "dropdown"
        }
      ]

      CacheHelpers.put_i18n_message("es", %{
        message_id: "fields.Checkbox String.one",
        definition: "same"
      })

      CacheHelpers.put_i18n_message("en", %{
        message_id: "fields.Checkbox String.two",
        definition: "same"
      })

      assert %{"i18n" => %{"value" => "one", "origin" => "user"}} =
               Parser.format_content(%{
                 content: content,
                 content_schema: schema,
                 domain_ids: [],
                 lang: "es"
               })
    end

    test "falls back to an unambiguous translation from another locale" do
      content = %{"i18n" => %{"value" => "one ENG", "origin" => "user"}}

      schema = [
        %{
          "cardinality" => "?",
          "group" => "group",
          "label" => "Checkbox String",
          "name" => "i18n",
          "type" => "string",
          "values" => %{"fixed" => ["one", "two"]},
          "widget" => "dropdown"
        }
      ]

      CacheHelpers.put_i18n_message("en", %{
        message_id: "fields.Checkbox String.one",
        definition: "one ENG"
      })

      assert %{"i18n" => %{"value" => "one", "origin" => "user"}} =
               Parser.format_content(%{
                 content: content,
                 content_schema: schema,
                 domain_ids: [],
                 lang: "es"
               })
    end

    test "leaves ambiguous translations unchanged" do
      content = %{"i18n" => %{"value" => "same", "origin" => "user"}}

      schema = [
        %{
          "cardinality" => "?",
          "group" => "group",
          "label" => "Checkbox String",
          "name" => "i18n",
          "type" => "string",
          "values" => %{"fixed" => ["one", "two"]},
          "widget" => "dropdown"
        }
      ]

      CacheHelpers.put_i18n_message("en", %{
        message_id: "fields.Checkbox String.one",
        definition: "same"
      })

      CacheHelpers.put_i18n_message("fr", %{
        message_id: "fields.Checkbox String.two",
        definition: "same"
      })

      assert ^content =
               Parser.format_content(%{
                 content: content,
                 content_schema: schema,
                 domain_ids: [],
                 lang: "es"
               })
    end

    test "falls back to translated values for switch fields" do
      content = %{"i18n" => %{"value" => "two ENG", "origin" => "user"}}

      schema = [
        %{
          "cardinality" => "?",
          "group" => "group",
          "label" => "Checkbox String",
          "name" => "i18n",
          "type" => "string",
          "values" => %{"switch" => %{"on" => "other", "values" => %{"one" => ["one", "two"]}}},
          "widget" => "dropdown"
        }
      ]

      CacheHelpers.put_i18n_message("en", %{
        message_id: "fields.Checkbox String.two",
        definition: "two ENG"
      })

      assert %{"i18n" => %{"value" => "two", "origin" => "user"}} =
               Parser.format_content(%{
                 content: content,
                 content_schema: schema,
                 domain_ids: [],
                 lang: "es"
               })
    end

    test "prefer original fixed value to a colliding translation" do
      content = %{"i18n" => %{"value" => "shared", "origin" => "user"}}

      schema = [
        %{
          "cardinality" => "?",
          "group" => "group",
          "label" => "Checkbox String",
          "name" => "i18n",
          "type" => "string",
          "values" => %{"fixed" => ["shared", "other"]},
          "widget" => "dropdown"
        }
      ]

      CacheHelpers.put_i18n_message("en", %{
        message_id: "fields.Checkbox String.other",
        definition: "shared"
      })

      CacheHelpers.put_i18n_message("es", %{
        message_id: "fields.Checkbox String.shared",
        definition: "shared"
      })

      assert %{"i18n" => %{"value" => "shared", "origin" => "user"}} =
               Parser.format_content(%{
                 content: content,
                 content_schema: schema,
                 domain_ids: [],
                 lang: "es"
               })
    end

    test "keeps an unknown value for validation" do
      content = %{"i18n" => %{"value" => "unknown", "origin" => "user"}}

      schema = [
        %{
          "cardinality" => "?",
          "group" => "group",
          "label" => "Checkbox String",
          "name" => "i18n",
          "type" => "string",
          "values" => %{"fixed" => ["one", "two"]},
          "widget" => "dropdown"
        }
      ]

      assert ^content =
               Parser.format_content(%{
                 content: content,
                 content_schema: schema,
                 domain_ids: [],
                 lang: "es"
               })
    end

    test "format fixed values with single cardinality and lang" do
      content = %{"i18n" => %{"value" => "uno", "origin" => "user"}}

      schema = [
        %{
          "cardinality" => "?",
          "group" => "group",
          "label" => "label i18n",
          "name" => "i18n",
          "type" => "string",
          "values" => %{"fixed" => ["one", "two", "three"]},
          "widget" => "dropdown"
        }
      ]

      CacheHelpers.put_i18n_message("es", %{
        message_id: "fields.label i18n.one",
        definition: "uno"
      })

      assert %{"i18n" => %{"value" => "one", "origin" => "user"}} =
               Parser.format_content(%{
                 content: content,
                 content_schema: schema,
                 domain_ids: [],
                 lang: "es"
               })
    end

    test "format fixed values with single cardinality and lang but not 18n key" do
      content = %{"i18n" => %{"value" => "uno", "origin" => "user"}}

      schema = [
        %{
          "cardinality" => "?",
          "group" => "group",
          "label" => "label i18n",
          "name" => "i18n",
          "type" => "string",
          "values" => %{"fixed" => ["one", "two", "three"]},
          "widget" => "dropdown"
        }
      ]

      assert %{"i18n" => %{"value" => "uno", "origin" => "user"}} =
               Parser.format_content(%{
                 content: content,
                 content_schema: schema,
                 domain_ids: [],
                 lang: "es"
               })
    end

    test "format fixed values with multiple cardinality and lang" do
      content = %{"i18n" => %{"value" => "uno|dos", "origin" => "user"}}

      schema = [
        %{
          "cardinality" => "+",
          "group" => "group",
          "label" => "label i18n",
          "name" => "i18n",
          "type" => "string",
          "values" => %{"fixed" => ["one", "two", "three"]},
          "widget" => "checkbox"
        }
      ]

      CacheHelpers.put_i18n_message("es", %{
        message_id: "fields.label i18n.one",
        definition: "uno"
      })

      CacheHelpers.put_i18n_message("es", %{
        message_id: "fields.label i18n.two",
        definition: "dos"
      })

      assert %{"i18n" => %{"value" => ["one", "two"], "origin" => "user"}} =
               Parser.format_content(%{
                 content: content,
                 content_schema: schema,
                 domain_ids: [],
                 lang: "es"
               })
    end

    test "format fixed values with multiple cardinality and lang but not i18n key" do
      content = %{"i18n" => %{"value" => "uno|dos", "origin" => "user"}}

      schema = [
        %{
          "cardinality" => "+",
          "group" => "group",
          "label" => "label i18n",
          "name" => "i18n",
          "type" => "string",
          "values" => %{"fixed" => ["one", "two", "three"]},
          "widget" => "checkbox"
        }
      ]

      assert %{"i18n" => %{"value" => ["uno", "dos"], "origin" => "user"}} =
               Parser.format_content(%{
                 content: content,
                 content_schema: schema,
                 domain_ids: [],
                 lang: "es"
               })
    end

    test "format fixed values with multiple cardinality and some missing 18n key" do
      content = %{"i18n" => %{"value" => "uno|tres", "origin" => "user"}}

      schema = [
        %{
          "cardinality" => "+",
          "group" => "group",
          "label" => "label i18n",
          "name" => "i18n",
          "type" => "string",
          "values" => %{"fixed" => ["one", "two", "three"]},
          "widget" => "checkbox"
        }
      ]

      CacheHelpers.put_i18n_message("es", %{
        message_id: "fields.label i18n.one",
        definition: "uno"
      })

      CacheHelpers.put_i18n_message("es", %{
        message_id: "fields.label i18n.two",
        definition: "dos"
      })

      assert %{"i18n" => %{"value" => ["one", "tres"], "origin" => "user"}} =
               Parser.format_content(%{
                 content: content,
                 content_schema: schema,
                 domain_ids: [],
                 lang: "es"
               })
    end

    test "format value as map with value and origin" do
      content = %{
        "term1" => %{"value" => "value1", "origin" => "user"},
        "term2" => %{"value" => "value2", "origin" => "ai"},
        "term3" => %{"value" => "value3", "origin" => "default"},
        "term4" => %{"value" => "value4", "origin" => "autogenerated"}
      }

      schema =
        Enum.map(content, fn {key, _} ->
          %{
            "cardinality" => "1",
            "group" => "Basic",
            "label" => "#{key} label",
            "name" => key,
            "type" => "string",
            "values" => nil,
            "widget" => "string"
          }
        end)

      assert content ==
               Parser.format_content(%{
                 content: content,
                 content_schema: schema,
                 domain_ids: []
               })
    end

    test "format content with default values" do
      content = %{
        "term1" => %{"value" => "value1", "origin" => "user"},
        "term2" => %{"value" => "one|two", "origin" => "ai"}
      }

      schema = [
        %{
          "cardinality" => "1",
          "group" => "Basic",
          "label" => "term1 label",
          "name" => "term1",
          "type" => "string",
          "values" => nil,
          "widget" => "string"
        },
        %{
          "cardinality" => "+",
          "group" => "group",
          "label" => "term2 label",
          "name" => "term2",
          "type" => "string",
          "values" => %{"fixed" => ["one", "two", "three"]},
          "widget" => "checkbox"
        },
        %{
          "cardinality" => "1",
          "default" => %{"value" => "default value", "origin" => "default"},
          "group" => "Basic",
          "label" => "default1 label",
          "name" => "default1",
          "type" => "string",
          "values" => nil,
          "widget" => "string"
        },
        %{
          "cardinality" => "1",
          "default" => %{"value" => ["one", "two"], "origin" => "default"},
          "group" => "Basic",
          "label" => "default2 label",
          "name" => "default2",
          "type" => "string",
          "values" => %{"fixed" => ["one", "two", "three"]},
          "widget" => "checkbox"
        }
      ]

      assert %{
               "term1" => %{"value" => "value1", "origin" => "user"},
               "term2" => %{"origin" => "ai", "value" => ["one", "two"]},
               "default1" => %{"value" => "default value", "origin" => "default"},
               "default2" => %{"origin" => "default", "value" => ["one", "two"]}
             } ==
               Parser.format_content(%{
                 content: content,
                 content_schema: schema,
                 domain_ids: []
               })
    end

    test "format user and group values with multiple cardinality" do
      schema = [
        %{
          "cardinality" => "*",
          "name" => "data_owner",
          "type" => "user_group",
          "label" => "List of users/groups",
          "values" => %{"processed_users" => [], "role_groups" => "Data Owner"},
          "widget" => "dropdown"
        },
        %{
          "cardinality" => "+",
          "name" => "data_officer",
          "type" => "user",
          "label" => "List of users",
          "values" => %{"processed_users" => [], "role_users" => "Data Officer"},
          "widget" => "dropdown"
        }
      ]

      content = %{
        "data_owner" => %{"origin" => "file", "value" => "user:user|group:group"},
        "data_officer" => %{"origin" => "file", "value" => "user|user1"}
      }

      assert %{
               "data_owner" => %{"origin" => "file", "value" => ["user:user", "group:group"]},
               "data_officer" => %{"origin" => "file", "value" => ["user", "user1"]}
             } ==
               Parser.format_content(%{
                 content: content,
                 content_schema: schema,
                 domain_ids: []
               })
    end

    test "format_content normalizes legacy user_group group names to canonical names" do
      %{name: group_name} =
        CacheHelpers.insert_group(%{name: "legacy group", alias: "canonical-group"})

      schema = [
        %{
          "cardinality" => "?",
          "name" => "data_owner",
          "type" => "user_group",
          "label" => "Data Owner",
          "values" => %{"processed_users" => [], "role_groups" => "Data Owner"},
          "widget" => "dropdown"
        }
      ]

      content = %{
        "data_owner" => %{"origin" => "file", "value" => "group:#{group_name}"}
      }

      assert Parser.format_content(%{
               content: content,
               content_schema: schema,
               domain_ids: []
             }) == %{
               "data_owner" => %{"origin" => "file", "value" => "group:#{group_name}"}
             }
    end

    test "format_content normalizes unprefixed legacy user_group group names to canonical names" do
      %{name: group_name} =
        CacheHelpers.insert_group(%{name: "legacy group no prefix", alias: "canonical-no-prefix"})

      schema = [
        %{
          "cardinality" => "?",
          "name" => "data_owner",
          "type" => "user_group",
          "label" => "Data Owner",
          "values" => %{"processed_users" => [], "role_groups" => "Data Owner"},
          "widget" => "dropdown"
        }
      ]

      content = %{
        "data_owner" => %{"origin" => "file", "value" => group_name}
      }

      assert Parser.format_content(%{
               content: content,
               content_schema: schema,
               domain_ids: []
             }) == %{
               "data_owner" => %{"origin" => "file", "value" => "group:#{group_name}"}
             }
    end

    test "format_content normalizes legacy group values to canonical names" do
      %{name: group_name} =
        CacheHelpers.insert_group(%{name: "legacy group name", alias: "canonical-group-alias"})

      schema = [
        %{
          "cardinality" => "?",
          "name" => "group_field",
          "type" => "group",
          "label" => "Group Field",
          "values" => %{"role_groups" => "Data Owner"},
          "widget" => "dropdown"
        }
      ]

      content = %{
        "group_field" => %{"origin" => "file", "value" => "group:#{group_name}"}
      }

      assert Parser.format_content(%{
               content: content,
               content_schema: schema,
               domain_ids: []
             }) == %{
               "group_field" => %{"origin" => "file", "value" => group_name}
             }
    end

    test "format_content normalizes unprefixed legacy group values to canonical names" do
      %{name: group_name} =
        CacheHelpers.insert_group(%{
          name: "legacy group name no prefix",
          alias: "canonical-group-alias-no-prefix"
        })

      schema = [
        %{
          "cardinality" => "?",
          "name" => "group_field",
          "type" => "group",
          "label" => "Group Field",
          "values" => %{"role_groups" => "Data Owner"},
          "widget" => "dropdown"
        }
      ]

      content = %{
        "group_field" => %{"origin" => "file", "value" => group_name}
      }

      assert Parser.format_content(%{
               content: content,
               content_schema: schema,
               domain_ids: []
             }) == %{
               "group_field" => %{"origin" => "file", "value" => group_name}
             }
    end

    test "returns error for numbers with invalid format" do
      schema = [
        %{
          "cardinality" => "?",
          "default" => %{"value" => "", "origin" => "default"},
          "description" => "Input your integer",
          "label" => "Number",
          "name" => "input_integer",
          "type" => "integer",
          "widget" => "number",
          "values" => nil
        },
        %{
          "cardinality" => "?",
          "default" => %{"value" => "", "origin" => "default"},
          "description" => "Input your float",
          "label" => "Number",
          "name" => "input_float",
          "type" => "float",
          "widget" => "number",
          "values" => nil
        }
      ]

      content = %{
        "input_float" => %{"origin" => "file", "value" => "foo"},
        "input_integer" => %{"origin" => "file", "value" => "bar"}
      }

      fields =
        Parser.format_content(%{
          content: content,
          content_schema: schema,
          domain_ids: []
        })

      assert fields["input_float"]["value"] == {:error, :invalid_format}
      assert fields["input_integer"]["value"] == {:error, :invalid_format}
    end

    test "returns error for numbers with float format" do
      schema = [
        %{
          "cardinality" => "?",
          "default" => %{"value" => "", "origin" => "default"},
          "description" => "Input your integer",
          "label" => "Number",
          "name" => "input_integer",
          "type" => "integer",
          "widget" => "number",
          "values" => nil
        }
      ]

      content = %{
        "input_integer" => %{"origin" => "file", "value" => "1.5"}
      }

      fields =
        Parser.format_content(%{
          content: content,
          content_schema: schema,
          domain_ids: []
        })

      assert fields["input_integer"]["value"] == {:error, :invalid_format}
    end

    test "formats values of type dynamic table for bulk upload" do
      schema = [
        %{
          "name" => "Table Field",
          "label" => "Table Field",
          "type" => "dynamic_table",
          "cardinality" => "*",
          "values" => %{
            "table_columns" => [
              %{
                "cardinality" => "1",
                "default" => %{"value" => "", "origin" => "user"},
                "label" => "First Column",
                "name" => "First Column",
                "type" => "string",
                "values" => nil,
                "widget" => "dropdown"
              },
              %{
                "cardinality" => "?",
                "default" => %{"origin" => "default", "value" => ""},
                "label" => "Second Column",
                "name" => "Second Column",
                "type" => "string",
                "values" => nil,
                "widget" => "string"
              }
            ]
          }
        }
      ]

      # Valid table content
      content = %{
        "Table Field" => %{
          "origin" => "file",
          "value" =>
            "First Column;Second Column\r\nFirst Field;Second Field\r\nThird Field;Fourth Field"
        }
      }

      assert Parser.format_content(%{
               content: content,
               content_schema: schema,
               domain_ids: []
             }) == %{
               "Table Field" => %{
                 "origin" => "file",
                 "value" => [
                   %{
                     "First Column" => %{"value" => "First Field", "origin" => "file"},
                     "Second Column" => %{"value" => "Second Field", "origin" => "file"}
                   },
                   %{
                     "First Column" => %{"value" => "Third Field", "origin" => "file"},
                     "Second Column" => %{"value" => "Fourth Field", "origin" => "file"}
                   }
                 ]
               }
             }

      # Empty table content
      content = %{
        "Table Field" => %{
          "origin" => "file",
          "value" => ""
        }
      }

      assert Parser.format_content(%{
               content: content,
               content_schema: schema,
               domain_ids: []
             }) == %{"Table Field" => %{"origin" => "file", "value" => []}}

      # Empty values in every row
      content = %{
        "Table Field" => %{
          "origin" => "file",
          "value" => "First Column;Second Column\r\n;;;;\r\n;Second Value\r\nThird Value"
        }
      }

      assert Parser.format_content(%{
               content: content,
               content_schema: schema,
               domain_ids: []
             }) == %{
               "Table Field" => %{
                 "origin" => "file",
                 "value" => [
                   %{
                     "First Column" => %{"value" => "", "origin" => "file"},
                     "Second Column" => %{"value" => "", "origin" => "file"}
                   },
                   %{
                     "First Column" => %{"value" => "", "origin" => "file"},
                     "Second Column" => %{"value" => "Second Value", "origin" => "file"}
                   },
                   %{"First Column" => %{"value" => "Third Value", "origin" => "file"}}
                 ]
               }
             }
    end

    test "formats values of type table for bulk upload" do
      schema = [
        %{
          "name" => "Table Field",
          "label" => "Table Field",
          "type" => "table",
          "cardinality" => "*",
          "values" => %{
            "table_columns" => [
              %{"mandatory" => true, "name" => "First Column"},
              %{"mandatory" => true, "name" => "Second Column"}
            ]
          }
        }
      ]

      # Valid table content
      content = %{
        "Table Field" => %{
          "origin" => "file",
          "value" =>
            "First Column;Second Column\r\nFirst Field;Second Field\r\nThird Field;Fourth Field"
        }
      }

      assert Parser.format_content(%{
               content: content,
               content_schema: schema,
               domain_ids: []
             }) == %{
               "Table Field" => %{
                 "origin" => "file",
                 "value" => [
                   %{"First Column" => "First Field", "Second Column" => "Second Field"},
                   %{"First Column" => "Third Field", "Second Column" => "Fourth Field"}
                 ]
               }
             }

      # Empty table content
      content = %{
        "Table Field" => %{
          "origin" => "file",
          "value" => ""
        }
      }

      assert Parser.format_content(%{
               content: content,
               content_schema: schema,
               domain_ids: []
             }) == %{"Table Field" => %{"origin" => "file", "value" => []}}

      # Empty values in every row
      content = %{
        "Table Field" => %{
          "origin" => "file",
          "value" => "First Column;Second Column\r\n;;;;\r\n;Second Value\r\nThird Value"
        }
      }

      assert Parser.format_content(%{
               content: content,
               content_schema: schema,
               domain_ids: []
             }) == %{
               "Table Field" => %{
                 "origin" => "file",
                 "value" => [
                   %{"First Column" => "", "Second Column" => ""},
                   %{"First Column" => "", "Second Column" => "Second Value"},
                   %{"First Column" => "Third Value"}
                 ]
               }
             }
    end

    test "format hierarchy values" do
      schema = [
        %{
          "cardinality" => "?",
          "default" => %{"origin" => "default", "value" => ""},
          "definition" => "alias",
          "group" => "",
          "label" => "alias",
          "name" => "alias",
          "type" => "string",
          "values" => nil,
          "widget" => "string"
        },
        %{
          "ai_suggestion" => false,
          "cardinality" => "?",
          "default" => %{"origin" => "default", "value" => ""},
          "definition" => "Ontology",
          "group" => "",
          "label" => "Ontology",
          "name" => "Ontology",
          "subscribable" => false,
          "type" => "hierarchy",
          "values" => %{"hierarchy" => %{"id" => 1, "min_depth" => "1"}},
          "widget" => "dropdown"
        }
      ]

      content = %{
        "Ontology" => %{"origin" => "file", "value" => "/Ont1/Ont 1.1"},
        "alias" => %{"origin" => "file", "value" => "Alias of product 2"}
      }

      CacheHelpers.insert_hierarchy(
        id: 1,
        nodes: [
          build(:node, %{
            key: "8",
            node_id: 8,
            parent_id: nil,
            name: "Ont 4",
            path: "/Ont 4",
            description: "asdfl, asflkj"
          }),
          build(:node, %{
            key: "7_3",
            node_id: 7,
            parent_id: 3,
            name: "Ont 3.1",
            path: "/Ont 3/Ont 3.1"
          }),
          build(:node, %{key: "3", node_id: 3, parent_id: nil, name: "Ont 3", path: "/Ont 3"}),
          build(:node, %{key: "2", node_id: 2, parent_id: nil, name: "Ont 2", path: "/Ont 2"}),
          build(:node, %{
            key: "6_5",
            node_id: 6,
            parent_id: 5,
            name: "Ont 1.2.1",
            path: "/Ont1/Ont 1.2/Ont 1.2.1"
          }),
          build(:node, %{
            key: "5_1",
            node_id: 5,
            parent_id: 1,
            name: "Ont 1.2",
            path: "/Ont1/Ont 1.2"
          }),
          build(:node, %{
            key: "4_1",
            node_id: 4,
            parent_id: 1,
            name: "Ont 1.1",
            path: "/Ont1/Ont 1.1"
          }),
          build(:node, %{key: "1", node_id: 1, parent_id: nil, name: "Ont1", path: "/Ont1"})
        ]
      )

      assert %{
               "Ontology" => %{"origin" => "file", "value" => "4_1"},
               "alias" => %{"origin" => "file", "value" => "Alias of product 2"}
             } ==
               Parser.format_content(%{
                 content: content,
                 content_schema: schema,
                 domain_ids: []
               })
    end
  end

  describe "get_from_content/2" do
    test "return value from content for a given key" do
      content = %{
        "term1" => %{"value" => "value1", "origin" => "user"},
        "term2" => %{"value" => "value2", "origin" => "ai"},
        "term3" => %{"value" => "value3", "origin" => "default"}
      }

      assert %{
               "term1" => "value1",
               "term2" => "value2",
               "term3" => "value3"
             } = Parser.get_from_content(content, "value")

      assert %{
               "term1" => "user",
               "term2" => "ai",
               "term3" => "default"
             } = Parser.get_from_content(content, "origin")
    end
  end

  describe "append_parsed_fields/3" do
    test "formats type url without name" do
      url_value = "url_value"
      fields = [%{"type" => "url", "name" => @field_name}]
      content = %{@atom_field_name => %{"value" => %{url_value: url_value}, "origin" => "user"}}

      assert Parser.append_parsed_fields([], fields, content) == [url_value]
    end

    test "formats type url with name" do
      url_name = "url_name"
      url_value = "url_value"
      fields = [%{"type" => "url", "name" => @field_name}]

      content = %{
        @atom_field_name => %{
          "value" => %{url_name: url_name, url_value: url_value},
          "origin" => "user"
        }
      }

      assert Parser.append_parsed_fields([], fields, content) == ["[#{url_name}] (#{url_value})"]
    end

    test "formats type multiple url without name" do
      url_value = "url_value"
      url_value_2 = "url_value_2"
      fields = [%{"type" => "url", "name" => @field_name}]

      content = %{
        @atom_field_name => %{
          "value" => [
            %{url_name: "", url_value: url_value},
            %{url_value: url_value_2}
          ],
          "origin" => "user"
        }
      }

      assert Parser.append_parsed_fields([], fields, content) == ["#{url_value}|#{url_value_2}"]
    end

    test "formats type multiple url with name" do
      url_name = "url_name"
      url_value = "url_value"
      url_name_2 = "url_name_2"
      url_value_2 = "url_value_2"

      fields = [%{"type" => "url", "name" => @field_name}]

      content = %{
        @atom_field_name => %{
          "value" => [
            %{url_name: url_name, url_value: url_value},
            %{url_name: url_name_2, url_value: url_value_2}
          ],
          "origin" => "user"
        }
      }

      assert Parser.append_parsed_fields([], fields, content) == [
               "[#{url_name}] (#{url_value})|[#{url_name_2}] (#{url_value_2})"
             ]
    end

    test "formats type url without value" do
      fields = [%{"type" => "url", "name" => @field_name}]
      content = %{@atom_field_name => %{"value" => %{url_value: ""}, "origin" => "user"}}

      assert Parser.append_parsed_fields([], fields, content) == [""]
    end

    test "formats type domain using external id by default and if specified" do
      %{id: domain_id_1} = CacheHelpers.put_domain(external_id: "domain_1_external_id")
      %{id: domain_id_2} = CacheHelpers.put_domain(external_id: "domain_2_external_id")

      fields = [%{"type" => "domain", "name" => @field_name}]

      content = %{
        @atom_field_name => %{"value" => [domain_id_1, domain_id_2], "origin" => "user"}
      }

      assert Parser.append_parsed_fields([], fields, content) == [
               "domain_1_external_id|domain_2_external_id"
             ]

      assert Parser.append_parsed_fields([], fields, content,
               domain_type: :with_domain_external_id
             ) == [
               "domain_1_external_id|domain_2_external_id"
             ]
    end

    test "formats type domain using name when specified" do
      %{id: domain_id_1} =
        CacheHelpers.put_domain(external_id: "domain_1_external_id", name: "domain_1_name")

      %{id: domain_id_2} =
        CacheHelpers.put_domain(external_id: "domain_2_external_id", name: "domain_2_name")

      fields = [%{"type" => "domain", "name" => @field_name}]

      content = %{
        @atom_field_name => %{"value" => [domain_id_1, domain_id_2], "origin" => "user"}
      }

      assert Parser.append_parsed_fields([], fields, content, domain_type: :with_domain_name) == [
               "domain_1_name|domain_2_name"
             ]
    end

    test "formats type hierarchy" do
      %{nodes: [%{name: node1_name}, %{name: node2_name}]} =
        CacheHelpers.insert_hierarchy(
          id: 1927,
          nodes: [
            build(:node, %{node_id: 50, parent_id: nil, hierarchy_id: 1927}),
            build(:node, %{node_id: 51, parent_id: nil, hierarchy_id: 1927})
          ]
        )

      fields = [
        %{
          "type" => "hierarchy",
          "name" => @field_name,
          "values" => %{"hierarchy" => %{"id" => 1927}}
        }
      ]

      content = %{@atom_field_name => %{"value" => ["1927_50", "1927_51"], "origin" => "user"}}

      assert Parser.append_parsed_fields([], fields, content) == ["/#{node1_name}|/#{node2_name}"]
    end

    test "formats type system" do
      fields = [%{"type" => "system", "name" => @field_name}]
      content = %{@atom_field_name => %{"value" => %{name: "system"}, "origin" => "user"}}

      assert Parser.append_parsed_fields([], fields, content) == ["system"]
    end

    test "formats user_group values with alias for export when present" do
      %{name: group_name, alias: group_alias} =
        CacheHelpers.insert_group(%{name: "legacy group name", alias: "canonical-group-alias"})

      fields = [%{"type" => "user_group", "name" => @field_name}]

      content = %{
        @atom_field_name => %{"value" => "group:#{group_name}", "origin" => "user"}
      }

      assert Parser.append_parsed_fields([], fields, content) == ["group:#{group_alias}"]
    end

    test "formats user_group values with name for export when alias is missing" do
      %{name: group_name} = CacheHelpers.insert_group(%{name: "foo bar", alias: nil})

      fields = [%{"type" => "user_group", "name" => @field_name}]

      content = %{
        @atom_field_name => %{"value" => "group:#{group_name}", "origin" => "user"}
      }

      assert Parser.append_parsed_fields([], fields, content) == ["group:#{group_name}"]
    end

    test "formats group field values with alias for export when present" do
      %{name: group_name, alias: group_alias} =
        CacheHelpers.insert_group(%{name: "legacy group field", alias: "canonical-group-field"})

      fields = [%{"type" => "group", "name" => @field_name}]

      content = %{
        @atom_field_name => %{"value" => "group:#{group_name}", "origin" => "user"}
      }

      assert Parser.append_parsed_fields([], fields, content) == [group_alias]
    end

    test "formats group field values with name for export when alias is missing" do
      %{name: group_name} = CacheHelpers.insert_group(%{name: "bar baz", alias: nil})

      fields = [%{"type" => "group", "name" => @field_name}]

      content = %{
        @atom_field_name => %{"value" => group_name, "origin" => "user"}
      }

      assert Parser.append_parsed_fields([], fields, content) == [group_name]
    end

    test "keeps unknown group values unchanged for export" do
      fields = [%{"type" => "user_group", "name" => @field_name}]
      content = %{@atom_field_name => %{"value" => "group:unknown-group", "origin" => "user"}}

      assert Parser.append_parsed_fields([], fields, content) == ["group:unknown-group"]
    end

    test "formats fixed tuple" do
      values = [
        %{"value" => "v1", "text" => "t1"},
        %{"value" => "v2", "text" => "t2"}
      ]

      fields = [
        %{
          "label" => "bar",
          "type" => "string",
          "name" => @field_name,
          "values" => %{"fixed_tuple" => values}
        }
      ]

      content = %{@atom_field_name => %{"value" => ["v1", "v2"], "origin" => "user"}}

      assert Parser.append_parsed_fields([], fields, content) == ["t1|t2"]
    end

    test "formats fixed tuple with i18n" do
      values = [
        %{"value" => "v1", "text" => "t1"},
        %{"value" => "v2", "text" => "t2"}
      ]

      fields = [
        %{
          "label" => "bar",
          "type" => "string",
          "name" => @field_name,
          "values" => %{"fixed_tuple" => values}
        }
      ]

      content = %{@atom_field_name => %{"value" => ["v1", "v2"], "origin" => "user"}}

      lang = "en"

      CacheHelpers.put_i18n_message(lang, %{message_id: "fields.bar.t1", definition: "english_t1"})

      assert Parser.append_parsed_fields([], fields, content, lang: lang) == ["english_t1|t2"]
    end

    test "formats fixed with i18n" do
      fields = [
        %{
          "label" => "bar",
          "type" => "string",
          "name" => @field_name,
          "values" => %{"fixed" => ["v1", "v2", "v3"]}
        }
      ]

      content = %{@atom_field_name => %{"value" => ["v1", "v2"], "origin" => "user"}}

      lang = "en"

      CacheHelpers.put_i18n_message(lang, %{message_id: "fields.bar.v1", definition: "english_v1"})

      CacheHelpers.put_i18n_message(lang, %{message_id: "fields.bar.v3", definition: "english_v3"})

      assert Parser.append_parsed_fields([], fields, content, lang: lang) == ["english_v1|v2"]
    end

    test "formats switch on with i18n" do
      fields = [
        %{
          "label" => "category",
          "mandatory" => %{"on" => "Dependent"},
          "name" => "Category",
          "type" => "string",
          "values" => %{"fixed" => ["a", "b", "c"]}
        },
        %{
          "label" => "dependent",
          "type" => "string",
          "mandatory" => %{"on" => "", "to_be" => []},
          "name" => "Dependent",
          "values" => %{
            "switch" => %{
              "on" => "Category",
              "values" => %{"A" => ["one"], "B" => ["two"]}
            }
          }
        }
      ]

      content = %{
        "Category" => %{"value" => "A", "origin" => "user"},
        "Dependent" => %{"value" => "one", "origin" => "user"}
      }

      lang = "es"

      CacheHelpers.put_i18n_message(lang, %{message_id: "fields.category.a", definition: "A"})
      CacheHelpers.put_i18n_message(lang, %{message_id: "fields.category.b", definition: "B"})
      CacheHelpers.put_i18n_message(lang, %{message_id: "fields.category.c", definition: "C"})

      CacheHelpers.put_i18n_message(lang, %{message_id: "fields.dependent.one", definition: "Uno"})

      CacheHelpers.put_i18n_message(lang, %{message_id: "fields.dependent.two", definition: "Dos"})

      assert Parser.append_parsed_fields([], fields, content, lang: lang) == ["A", "Uno"]
    end

    test "type table is formated as empty string" do
      assert Parser.append_parsed_fields([], %{"type" => "table"}, nil) == [""]
    end

    test "field named tags is formatted" do
      fields = [%{"name" => "tags"}]
      content = %{tags: %{"value" => ["tag1", "tag2"], "origin" => "user"}}

      assert Parser.append_parsed_fields([], fields, content) == ["tag1|tag2"]
    end

    test "formats field to string" do
      fields = [%{"name" => @field_name}]
      content = %{@atom_field_name => %{"value" => "value", "origin" => "user"}}

      assert Parser.append_parsed_fields([], fields, content) == ["value"]
    end

    test "parses table fields to binary for excel download" do
      content = %{
        "table_name" => %{
          "origin" => "file",
          "value" => [
            %{"col1" => "First Field"},
            %{"col2" => "Second Field", "col3" => "Third Field"}
          ]
        }
      }

      fields = [
        %{
          "type" => "table",
          "name" => "table_name",
          "values" => %{
            "table_columns" => [
              %{"name" => "col1", "mandatory" => true},
              %{"name" => "col2", "mandatory" => true},
              %{"name" => "col3", "mandatory" => true}
            ]
          }
        }
      ]

      assert Parser.append_parsed_fields([], fields, content, xlsx: true) == [
               [
                 "col1;col2;col3\nFirst Field;;\n;Second Field;Third Field",
                 {:align_vertical, :top}
               ]
             ]
    end

    test "parses dynamic table fields to binary for excel download" do
      content = %{
        "table_name" => %{
          "origin" => "file",
          "value" => [
            %{
              "col1" => %{"value" => "First Field"},
              "col4" => %{"value" => ["Fourth Field", "Fith Field"]}
            },
            %{"col2" => %{"value" => "Second Field"}, "col3" => %{"value" => "Third Field"}}
          ]
        }
      }

      fields = [
        %{
          "type" => "dynamic_table",
          "name" => "table_name",
          "values" => %{
            "table_columns" => [
              %{
                "cardinality" => "1",
                "default" => %{"value" => "", "origin" => "user"},
                "label" => "col1",
                "name" => "col1",
                "type" => "string",
                "values" => nil,
                "widget" => "string"
              },
              %{
                "cardinality" => "1",
                "default" => %{"origin" => "default", "value" => ""},
                "label" => "col2",
                "name" => "col2",
                "type" => "string",
                "values" => nil,
                "widget" => "string"
              },
              %{
                "cardinality" => "1",
                "default" => %{"origin" => "default", "value" => ""},
                "label" => "col3",
                "name" => "col3",
                "type" => "string",
                "values" => nil,
                "widget" => "string"
              },
              %{
                "cardinality" => "+",
                "default" => %{"origin" => "default", "value" => [""]},
                "label" => "col4",
                "name" => "col4",
                "type" => "string",
                "values" => nil,
                "widget" => "string"
              }
            ]
          }
        }
      ]

      assert Parser.append_parsed_fields([], fields, content, xlsx: true) == [
               [
                 "col1;col2;col3;col4\nFirst Field;;;Fourth Field|Fith Field\n;Second Field;Third Field;",
                 {:align_vertical, :top}
               ]
             ]
    end

    test "parses table fields to binary for non excel download" do
      content = %{
        "table_name" => %{
          "origin" => "file",
          "value" => [
            %{"col1" => "First Field"},
            %{"col2" => "Second Field", "col3" => "Third Field"}
          ]
        }
      }

      fields = [
        %{
          "type" => "table",
          "name" => "table_name",
          "values" => %{
            "table_columns" => [
              %{"name" => "col1", "mandatory" => true},
              %{"name" => "col2", "mandatory" => true},
              %{"name" => "col3", "mandatory" => true}
            ]
          }
        }
      ]

      assert Parser.append_parsed_fields([], fields, content) == [
               "col1;col2;col3\nFirst Field;;\n;Second Field;Third Field"
             ]
    end

    test "parses dynamic table fields to binary for non excel download" do
      content = %{
        "table_name" => %{
          "origin" => "file",
          "value" => [
            %{"col1" => %{"value" => "First Field"}},
            %{"col2" => %{"value" => "Second Field"}, "col3" => %{"value" => "Third Field"}}
          ]
        }
      }

      fields = [
        %{
          "type" => "dynamic_table",
          "name" => "table_name",
          "values" => %{
            "table_columns" => [
              %{
                "cardinality" => "1",
                "default" => %{"value" => "", "origin" => "user"},
                "label" => "col1",
                "name" => "col1",
                "type" => "string",
                "values" => nil,
                "widget" => "string"
              },
              %{
                "cardinality" => "1",
                "default" => %{"origin" => "default", "value" => ""},
                "label" => "col2",
                "name" => "col2",
                "type" => "string",
                "values" => nil,
                "widget" => "string"
              },
              %{
                "cardinality" => "1",
                "default" => %{"origin" => "default", "value" => ""},
                "label" => "col3",
                "name" => "col3",
                "type" => "string",
                "values" => nil,
                "widget" => "string"
              }
            ]
          }
        }
      ]

      assert Parser.append_parsed_fields([], fields, content) == [
               "col1;col2;col3\nFirst Field;;\n;Second Field;Third Field"
             ]
    end

    test "returns empty string if no rows when parses table" do
      content = %{
        "table_name" => %{
          "origin" => "file",
          "value" => []
        }
      }

      fields = [
        %{
          "type" => "table",
          "name" => "table_name",
          "values" => %{
            "table_columns" => [
              %{
                "cardinality" => "1",
                "default" => %{"value" => "", "origin" => "user"},
                "label" => "col1",
                "name" => "col1",
                "type" => "string",
                "values" => nil,
                "widget" => "string"
              },
              %{
                "cardinality" => "1",
                "default" => %{"origin" => "default", "value" => ""},
                "label" => "col2",
                "name" => "col2",
                "type" => "string",
                "values" => nil,
                "widget" => "string"
              },
              %{
                "cardinality" => "1",
                "default" => %{"origin" => "default", "value" => ""},
                "label" => "col3",
                "name" => "col3",
                "type" => "string",
                "values" => nil,
                "widget" => "string"
              }
            ]
          }
        }
      ]

      assert Parser.append_parsed_fields([], fields, content) == [""]
    end

    test "returns empty string if no rows when parsing dynamic table" do
      content = %{"table_name" => %{"origin" => "file", "value" => []}}

      fields = [
        %{
          "type" => "dynamic_table",
          "name" => "table_name",
          "values" => %{
            "table_columns" => [
              %{"name" => "col1"},
              %{"name" => "col2"},
              %{"name" => "col3"}
            ]
          }
        }
      ]

      assert Parser.append_parsed_fields([], fields, content) == [""]
    end

    test "formats translatable fields if translations is true" do
      content = %{
        "i18n_test_translated" => %{"value" => "Text English", "origin" => "user"},
        "i18n_test_translated_es" => %{"value" => "Texto Español", "origin" => "user"}
      }

      fields = [
        %{
          "cardinality" => "?",
          "default" => %{"value" => "", "origin" => "default"},
          "label" => "label_i18n_test_translated",
          "name" => "i18n_test_translated",
          "type" => "string",
          "values" => nil,
          "widget" => "string"
        }
      ]

      assert Parser.append_parsed_fields([], fields, content,
               lang: "es",
               translations: true,
               locales: ["en", "es"],
               default_locale: "en"
             ) == ["Text English", "Texto Español"]
    end

    test "format fields with browser lang if translations is false" do
      content = %{
        "i18n_test_translated" => %{"value" => "Text English", "origin" => "user"},
        "i18n_test_translated_es" => %{"value" => "Texto Español", "origin" => "user"}
      }

      fields = [
        %{
          "cardinality" => "?",
          "default" => %{"value" => "", "origin" => "default"},
          "label" => "label_i18n_test_translated",
          "name" => "i18n_test_translated",
          "type" => "string",
          "values" => nil,
          "widget" => "string"
        }
      ]

      assert Parser.append_parsed_fields([], fields, content,
               lang: "es",
               translations: false,
               locales: ["en", "es"],
               default_locale: "en"
             ) == ["Texto Español"]
    end

    test "format fields with default lang if translations is false and browser lang is no active lang" do
      content = %{
        "i18n_test_translated" => %{"value" => "Text English", "origin" => "user"},
        "i18n_test_translated_es" => %{"value" => "Texto Español", "origin" => "user"}
      }

      fields = [
        %{
          "cardinality" => "?",
          "default" => %{"value" => "", "origin" => "default"},
          "label" => "label_i18n_test_translated",
          "name" => "i18n_test_translated",
          "type" => "string",
          "values" => nil,
          "widget" => "string"
        }
      ]

      assert Parser.append_parsed_fields([], fields, content,
               lang: "ge",
               translations: false,
               locales: ["en", "es"],
               default_locale: "en"
             ) == ["Text English"]
    end

    test "formats date field for output using excel serial number" do
      fields = [
        %{
          "type" => "date",
          "name" => "date field",
          "label" => "date field",
          "cardinality" => "?",
          "values" => nil
        }
      ]

      content = %{"date field" => "2025-12-31"}

      assert Parser.append_parsed_fields([], fields, content, xlsx: true) == [
               [{:excelts, 46_022}, {:num_format, "dd-mm-yyyy"}]
             ]
    end

    test "formats datetime field without seconds for output using excel serial number" do
      fields = [
        %{
          "type" => "datetime",
          "name" => "datetime field",
          "label" => "datetime field",
          "cardinality" => "?",
          "values" => nil
        }
      ]

      content = %{"datetime field" => "2025-12-31T22:55"}

      result = Parser.append_parsed_fields([], fields, content, xlsx: true)
      [{:excelts, serial}, {:num_format, format}] = List.first(result)

      assert format == "dd-mm-yyyy hh:MM:ss"
      assert serial == 46_022.954861111111
    end

    test "formats datetime field with seconds for output using excel serial number" do
      fields = [
        %{
          "type" => "datetime",
          "name" => "datetime field",
          "label" => "datetime field",
          "cardinality" => "?",
          "values" => nil
        }
      ]

      content = %{"datetime field" => "2025-12-31T22:55:30"}

      result = Parser.append_parsed_fields([], fields, content, xlsx: true)
      [{:excelts, serial}, {:num_format, format}] = List.first(result)

      assert format == "dd-mm-yyyy hh:MM:ss"
      assert serial == 46_022.955208333333
    end

    test "returns plain value when date field cannot be transformed to excel serial" do
      fields = [
        %{
          "type" => "date",
          "name" => "date field",
          "label" => "date field",
          "cardinality" => "?",
          "values" => nil
        }
      ]

      content = %{"date field" => "invalid-date"}

      result = Parser.append_parsed_fields([], fields, content, xlsx: true)
      assert List.first(result) == "invalid-date"
    end

    test "returns plain value when datetime field cannot be transformed to excel serial" do
      fields = [
        %{
          "type" => "datetime",
          "name" => "datetime field",
          "label" => "datetime field",
          "cardinality" => "?",
          "values" => nil
        }
      ]

      content = %{"datetime field" => "invalid-datetime"}

      result = Parser.append_parsed_fields([], fields, content, xlsx: true)
      assert List.first(result) == "invalid-datetime"
    end

    test "returns plain value when date field is nil" do
      fields = [
        %{
          "type" => "date",
          "name" => "date field",
          "label" => "date field",
          "cardinality" => "?",
          "values" => nil
        }
      ]

      content = %{"date field" => nil}

      result = Parser.append_parsed_fields([], fields, content, xlsx: true)
      assert List.first(result) == ""
    end

    test "returns plain value when datetime field is empty string" do
      fields = [
        %{
          "type" => "datetime",
          "name" => "datetime field",
          "label" => "datetime field",
          "cardinality" => "?",
          "values" => nil
        }
      ]

      content = %{"datetime field" => ""}

      result = Parser.append_parsed_fields([], fields, content, xlsx: true)
      assert List.first(result) == ""
    end
  end

  describe "format_content/1 fixed values in any locale" do
    defp fixed_schema(widget, cardinality, label, values) do
      [
        %{
          "cardinality" => cardinality,
          "group" => "group",
          "label" => label,
          "name" => "i18n",
          "type" => "string",
          "values" => %{"fixed" => values},
          "widget" => widget
        }
      ]
    end

    defp format_i18n(value, schema, lang) do
      Parser.format_content(%{
        content: %{"i18n" => %{"value" => value, "origin" => "user"}},
        content_schema: schema,
        domain_ids: [],
        lang: lang
      })
    end

    test "dropdown accepts a value that exists only in a third locale" do
      schema = fixed_schema("dropdown", "?", "Checkbox String", ["C-a", "C-b"])

      CacheHelpers.put_i18n_message("en", %{
        message_id: "fields.Checkbox String.C-a",
        definition: "C-a ENG"
      })

      CacheHelpers.put_i18n_message("es", %{
        message_id: "fields.Checkbox String.C-a",
        definition: "C-a ESP"
      })

      CacheHelpers.put_i18n_message("fr", %{
        message_id: "fields.Checkbox String.C-a",
        definition: "C-a FRA"
      })

      # "C-a FRA" is neither the browser language (es) nor the original value
      assert %{"i18n" => %{"value" => "C-a", "origin" => "user"}} =
               format_i18n("C-a FRA", schema, "es")
    end

    test "checkbox accepts values in the browser, another and a third locale in one cell" do
      schema = fixed_schema("checkbox", "+", "Checkbox String", ["C-a", "C-b", "C-c"])

      for {lang, id, definition} <- [
            {"en", "C-a", "C-a ENG"},
            {"es", "C-b", "C-b ESP"},
            {"fr", "C-c", "C-c FRA"}
          ] do
        CacheHelpers.put_i18n_message(lang, %{
          message_id: "fields.Checkbox String.#{id}",
          definition: definition
        })
      end

      assert %{"i18n" => %{"value" => ["C-a", "C-b", "C-c"], "origin" => "user"}} =
               format_i18n("C-a ENG|C-b ESP|C-c FRA", schema, "en")
    end

    test "checkbox keeps original values and unknown values next to translated ones" do
      schema = fixed_schema("checkbox", "*", "Checkbox String", ["C-a", "C-b"])

      CacheHelpers.put_i18n_message("fr", %{
        message_id: "fields.Checkbox String.C-b",
        definition: "C-b FRA"
      })

      assert %{"i18n" => %{"value" => ["C-a", "C-b", "C-z"], "origin" => "user"}} =
               format_i18n("C-a|C-b FRA|C-z", schema, "en")
    end

    test "radio accepts a value that exists only in a third locale" do
      schema = fixed_schema("radio", "?", "Radio String", ["R-a", "R-b"])

      CacheHelpers.put_i18n_message("en", %{
        message_id: "fields.Radio String.R-b",
        definition: "R-b ENG"
      })

      CacheHelpers.put_i18n_message("pt", %{
        message_id: "fields.Radio String.R-b",
        definition: "R-b POR"
      })

      assert %{"i18n" => %{"value" => "R-b", "origin" => "user"}} =
               format_i18n("R-b POR", schema, "en")
    end

    test "radio maps a translated value to its original and leaves an untranslated one unchanged" do
      schema = fixed_schema("radio", "?", "Radio String", ["R-a", "R-b"])

      CacheHelpers.put_i18n_message("pt", %{
        message_id: "fields.Radio String.R-b",
        definition: "R-b POR"
      })

      assert %{"i18n" => %{"value" => "R-b", "origin" => "user"}} =
               format_i18n("R-b POR", schema, "en")

      assert %{"i18n" => %{"value" => "R-a 2", "origin" => "user"}} =
               format_i18n("R-a 2", schema, "en")
    end

    test "a value in the template list is kept even if it is the translation of another value" do
      schema = fixed_schema("dropdown", "?", "Priority", ["Critical", "High", "Medium", "Low"])

      for {value, label} <- [
            {"Critical", "High"},
            {"High", "Medium"},
            {"Medium", "Low"},
            {"Low", "Minor"}
          ] do
        CacheHelpers.put_i18n_message("en", %{
          message_id: "fields.Priority.#{value}",
          definition: label
        })
      end

      for value <- ["Critical", "High", "Medium", "Low"] do
        assert %{"i18n" => %{"value" => ^value, "origin" => "user"}} =
                 format_i18n(value, schema, "en")
      end

      assert %{"i18n" => %{"value" => "Low", "origin" => "user"}} =
               format_i18n("Minor", schema, "en")
    end

    test "a translation shared by two values in the browser language is left unchanged" do
      schema = fixed_schema("dropdown", "?", "Priority", ["Urgent", "Important", "Normal"])

      for {value, label} <- [
            {"Urgent", "Alta"},
            {"Important", "Alta"},
            {"Normal", "Media"}
          ] do
        CacheHelpers.put_i18n_message("es", %{
          message_id: "fields.Priority.#{value}",
          definition: label
        })
      end

      # "Alta" could be Urgent or Important, so the cell is not guessed
      assert %{"i18n" => %{"value" => "Alta", "origin" => "user"}} =
               format_i18n("Alta", schema, "es")

      assert %{"i18n" => %{"value" => "Normal", "origin" => "user"}} =
               format_i18n("Media", schema, "es")
    end

    test "a translation of a value that contains a dot maps to the whole value" do
      # Splitting the message id on "." would turn "Level 1.5" into "5"
      schema = fixed_schema("dropdown", "?", "Level", ["Level 1.5", "Level 2.5", "5"])

      CacheHelpers.put_i18n_messages("es", [
        %{message_id: "fields.Level.Level 1.5", definition: "Nivel 1,5"},
        %{message_id: "fields.Level.Level 2.5", definition: "Nivel 2,5"},
        %{message_id: "fields.Level.5", definition: "Cinco"}
      ])

      assert %{"i18n" => %{"value" => "Level 1.5", "origin" => "user"}} =
               format_i18n("Nivel 1,5", schema, "es")

      assert %{"i18n" => %{"value" => "5", "origin" => "user"}} =
               format_i18n("Cinco", schema, "es")
    end

    test "a translation of a value that was removed from the template is ignored" do
      # "Critical" is no longer in the template but its old translation is
      # still cached, so "High" is only ambiguous if the cache is trusted blindly
      schema = fixed_schema("dropdown", "?", "Priority", ["Urgent", "Important"])

      CacheHelpers.put_i18n_messages("en", [
        %{message_id: "fields.Priority.Urgent", definition: "High"},
        %{message_id: "fields.Priority.Critical", definition: "High"}
      ])

      assert %{"i18n" => %{"value" => "Urgent", "origin" => "user"}} =
               format_i18n("High", schema, "en")
    end

    test "a switch field without a values key leaves the content unchanged" do
      schema = [
        %{
          "cardinality" => "?",
          "group" => "group",
          "label" => "Priority",
          "name" => "i18n",
          "type" => "string",
          "values" => %{"switch" => %{"on" => "other_field"}},
          "widget" => "dropdown"
        }
      ]

      assert %{"i18n" => %{"value" => "High", "origin" => "user"}} =
               format_i18n("High", schema, "en")
    end
  end
end
