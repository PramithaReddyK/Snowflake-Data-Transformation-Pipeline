{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- set default_schema = target.schema -%}

    {%- if custom_schema_name is none -%}
        {{ default_schema }}

    {%- elif target.name == 'prod' -%}
        {# In prod, use the custom schema name directly (no env prefix) #}
        {{ custom_schema_name | trim }}

    {%- else -%}
        {# In dev/ci, prefix with the target schema to isolate environments #}
        {{ default_schema }}_{{ custom_schema_name | trim }}

    {%- endif -%}
{%- endmacro %}
