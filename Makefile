.PHONY: debug deps seed build run test docs clean
debug:
	dbt debug
deps:
	dbt deps
seed:
	dbt seed
build:
	dbt build
run:
	dbt run
test:
	dbt test
docs:
	dbt docs generate
clean:
	dbt clean
