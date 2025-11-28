
import pytest
from pathlib import Path
import json
from app.utils.config_loader import ConfigLoader

@pytest.fixture
def mock_config_dir(tmp_path: Path) -> Path:
    """Creates a temporary config directory with a test file."""
    config_dir = tmp_path / "config"
    config_dir.mkdir()

    # Create a test config file
    test_config = {
        "country": "Testland",
        "url": "http://test.gov",
        "selectors": {
            "item": ".item-class",
            "title": ".title-class"
        }
    }

    (config_dir / "testland.json").write_text(json.dumps(test_config))

    return config_dir

def test_load_existing_config(mock_config_dir: Path):
    """Tests that the ConfigLoader loads an existing JSON configuration."""
    loader = ConfigLoader(config_dir=mock_config_dir)
    config = loader.load("testland")

    assert config["country"] == "Testland"
    assert config["url"] == "http://test.gov"
    assert config["selectors"]["title"] == ".title-class"

def test_list_available_configs(mock_config_dir: Path):
    """Tests that the ConfigLoader correctly lists available configurations."""
    # Add another file to test the listing
    (mock_config_dir / "anothertest.json").write_text("{}")

    loader = ConfigLoader(config_dir=mock_config_dir)
    available_configs = loader.list_available_configs()

    assert isinstance(available_configs, list)
    assert len(available_configs) == 2
    assert "testland" in available_configs
    assert "anothertest" in available_configs
    assert available_configs == ["anothertest", "testland"] # Should be sorted

def test_config_not_found(mock_config_dir: Path):
    """Tests that a proper exception is raised if the configuration does not exist."""
    from fastapi import HTTPException

    loader = ConfigLoader(config_dir=mock_config_dir)

    with pytest.raises(HTTPException) as exc_info:
        loader.load("nonexistent")

    assert exc_info.value.status_code == 404
    assert "Configuración no encontrada para 'nonexistent'" in exc_info.value.detail

def test_initialization_with_nonexistent_dir():
    """Tests that the ConfigLoader fails if the config directory does not exist."""
    non_existent_dir = Path("/tmp/non_existent_dir_for_testing")

    with pytest.raises(FileNotFoundError) as exc_info:
        ConfigLoader(config_dir=non_existent_dir)

    assert "Directorio de configuración no encontrado" in str(exc_info.value)
